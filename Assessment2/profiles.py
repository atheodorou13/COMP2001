import logging
from contextlib import closing
from datetime import date, datetime
from decimal import Decimal

import pyodbc
from connexion.context import context
from connexion.exceptions import ProblemException

from database import get_connection

logger = logging.getLogger(__name__)

PROFILE_FIELDS = {
    "user_id": "UserID",
    "username": "Username",
    "first_name": "FirstName",
    "last_name": "LastName",
    "about_me": "AboutMe",
    "location_id": "LocationID",
    "city": "City",
    "region": "Region",
    "country": "Country",
    "email": "Email",
    "phone_number": "PhoneNumber",
    "height_cm": "HeightCm",
    "weight_kg": "WeightKg",
    "date_of_birth": "DateOfBirth",
    "unit_preference": "UnitPreference",
    "activity_time_preference": "ActivityTimePreference",
    "role_id": "RoleID",
    "role_name": "RoleName",
}


def _json_value(value):
    if isinstance(value, Decimal):
        return float(value)
    if isinstance(value, datetime):
        return value.isoformat(timespec="milliseconds") + "Z"
    if isinstance(value, date):
        return value.isoformat()
    return value


def _read_profile(cursor, user_id):
    cursor.execute(
        "EXEC CW2.usp_ReadUserProfile @UserID = ?",
        (user_id,),
    )

    columns = [column[0] for column in cursor.description]
    rows = [
        dict(zip(columns, row))
        for row in cursor.fetchall()
    ]

    if not rows:
        raise ProblemException(
            status=404,
            title="Profile not found",
        )

    cursor.nextset()
    saved_trails = cursor.fetchall()

    profile = {
        name: _json_value(rows[0][column])
        for name, column in PROFILE_FIELDS.items()
    }

    profile["activities"] = [
        {
            "activity_type_id": row["ActivityTypeID"],
            "activity_name": row["ActivityName"],
        }
        for row in rows
        if row["ActivityTypeID"] is not None
    ]

    profile["saved_trails"] = [
        {
            "trail_id": row[0],
            "saved_at": _json_value(row[1]),
        }
        for row in saved_trails
    ]

    profile["statistics"] = {
        "favourite_activity_count": len(profile["activities"]),
        "saved_trail_count": len(profile["saved_trails"]),
    }

    return profile




def read_own_profile():
    return read_profile()


def read_profile(user_id=None):
    email = context["token_info"]["sub"]

    try:
        with closing(get_connection()) as connection:
            with closing(connection.cursor()) as cursor:
                cursor.execute(
                    "SELECT UserID, RoleID FROM CW2.USER_PROFILE "
                    "WHERE AuthEmail = ?",
                    (email,),
                )
                requester = cursor.fetchone()

                if requester is None:
                    raise ProblemException(
                        status=404,
                        title="Profile not found",
                    )

                target_id = (
                    requester[0] if user_id is None else user_id
                )

                # RoleID 2 is Administrator in CW2.ROLE.
                if target_id != requester[0] and requester[1] != 2:
                    raise ProblemException(
                        status=403,
                        title="Forbidden",
                        detail="You may only access your own profile.",
                    )

                return _read_profile(cursor, target_id), 200

    except pyodbc.Error as error:
        if "(50001)" in str(error):
            raise ProblemException(
                status=404,
                title="Profile not found",
            ) from None

        logger.exception("Database request failed")
        raise ProblemException(
            status=503,
            title="Database request failed",
            detail="Please try again later.",
        ) from None

def create_profile(body):
    email = context["token_info"]["sub"]
    username = body["username"].strip()

    if not username:
        raise ProblemException(
            status=400,
            title="Invalid username",
            detail="Username cannot be blank.",
        )

    try:
        with closing(get_connection()) as connection:
            with closing(connection.cursor()) as cursor:
                cursor.execute(
                    "EXEC CW2.usp_CreateUserProfile "
                    "@Username = ?, @AuthEmail = ?",
                    (username, email),
                )

                user_id = cursor.fetchone()[0]
                profile = _read_profile(cursor, user_id)

                connection.commit()

                return profile, 201, {
                    "Location": f"/api/profiles/{user_id}"
                }

    except pyodbc.Error as error:
        if any(
            code in str(error)
            for code in ("(2601)", "(2627)")
        ):
            raise ProblemException(
                status=409,
                title="Profile conflict",
                detail=(
                    "This account already has a profile, "
                    "or that username is already in use."
                ),
            ) from None

        logger.exception("Database request failed")
        raise ProblemException(
            status=503,
            title="Database request failed",
            detail="Please try again later.",
        ) from None

def _check_profile_access(cursor, user_id):
    email = context["token_info"]["sub"]

    cursor.execute(
        "SELECT UserID, RoleID FROM CW2.USER_PROFILE "
        "WHERE AuthEmail = ?",
        (email,),
    )
    requester = cursor.fetchone()

    if requester is None:
        raise ProblemException(
            status=404,
            title="Profile not found",
        )

    if user_id != requester[0] and requester[1] != 2:
        raise ProblemException(
            status=403,
            title="Forbidden",
            detail="You may only access your own profile.",
        )


def update_profile(user_id, body):
    username = body["username"].strip()

    if not username:
        raise ProblemException(
            status=400,
            title="Invalid username",
            detail="Username cannot be blank.",
        )

    try:
        with closing(get_connection()) as connection:
            with closing(connection.cursor()) as cursor:
                _check_profile_access(cursor, user_id)

                cursor.execute(
                    "EXEC CW2.usp_UpdateUserProfile "
                    "@UserID = ?, @Username = ?, "
                    "@FirstName = ?, @LastName = ?, "
                    "@AboutMe = ?, @LocationID = ?, "
                    "@Email = ?, @PhoneNumber = ?, "
                    "@HeightCm = ?, @WeightKg = ?, "
                    "@DateOfBirth = ?, @UnitPreference = ?, "
                    "@ActivityTimePreference = ?",
                    (
                        user_id,
                        username,
                        body.get("first_name"),
                        body.get("last_name"),
                        body.get("about_me"),
                        body.get("location_id"),
                        body.get("email"),
                        body.get("phone_number"),
                        body.get("height_cm"),
                        body.get("weight_kg"),
                        body.get("date_of_birth"),
                        body.get("unit_preference"),
                        body.get("activity_time_preference"),
                    ),
                )

                profile = _read_profile(cursor, user_id)
                connection.commit()

                return profile, 200

    except pyodbc.Error as error:
        message = str(error)

        if "(50001)" in message:
            raise ProblemException(
                status=404,
                title="Profile not found",
            ) from None

        if any(code in message for code in ("(2601)", "(2627)")):
            raise ProblemException(
                status=409,
                title="Profile conflict",
                detail="Username or contact email is already in use.",
            ) from None

        if "(547)" in message:
            raise ProblemException(
                status=400,
                title="Invalid profile information",
                detail="One or more values violate the database rules.",
            ) from None

        logger.exception("Database request failed")
        raise ProblemException(
            status=503,
            title="Database request failed",
            detail="Please try again later.",
        ) from None

def delete_profile(user_id):
    try:
        with closing(get_connection()) as connection:
            with closing(connection.cursor()) as cursor:
                _check_profile_access(cursor, user_id)

                cursor.execute(
                    "EXEC CW2.usp_DeleteUserProfile @UserID = ?",
                    (user_id,),
                )

                connection.commit()
                return None, 204

    except pyodbc.Error as error:
        if "(50001)" in str(error):
            raise ProblemException(
                status=404,
                title="Profile not found",
            ) from None

        logger.exception("Database request failed")
        raise ProblemException(
            status=503,
            title="Database request failed",
            detail="Please try again later.",
        ) from None