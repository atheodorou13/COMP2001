import requests
from connexion.exceptions import ProblemException

AUTH_URL = (
    "https://web.socem.plymouth.ac.uk/COMP2001/auth/api/users"
)


def verify_credentials(email, password):
    response = requests.post(
        AUTH_URL,
        json={"email": email, "password": password},
        timeout=10,
    )
    response.raise_for_status()

    return response.json() == ["Verified", "True"]

def basic_auth(username, password):
    try:
        verified = verify_credentials(username, password)
    except (requests.RequestException, ValueError):
        raise ProblemException(
            status=503,
            title="Authentication service unavailable",
            detail="Please try again later.",
        ) from None

    if not verified:
        return None

    return {"sub": username}

def check():
    return {"authenticated": True}, 200