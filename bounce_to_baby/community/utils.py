# community/utils.py
from urllib.parse import parse_qs
from rest_framework_simplejwt.tokens import UntypedToken
from rest_framework_simplejwt.exceptions import TokenError, InvalidToken
from django.contrib.auth import get_user_model
from django.conf import settings
from django.contrib.auth.models import AnonymousUser
from jwt import decode as jwt_decode
from django.core.exceptions import ObjectDoesNotExist

User = get_user_model()

def get_user_from_scope(scope):
    """
    Extract "token" query param from scope and return user or None.
    scope is the ASGI connection scope.
    """
    try:
        qs = parse_qs(scope.get("query_string").decode())
        token_list = qs.get("token") or qs.get("access_token")
        if not token_list:
            return None
        token = token_list[0]
        # Validate token
        try:
            # UntypedToken validates access/refresh but doesn't reveal identity,
            # we then decode to get user id (sub) using django settings SECRET_KEY + ALGORITHM
            UntypedToken(token)
        except TokenError:
            return None

        # Decode to get payload (subject)
        decoded_data = jwt_decode(token, settings.SECRET_KEY, algorithms=[settings.SIMPLE_JWT.get("ALGORITHM", "HS256")])
        user_id = decoded_data.get("user_id") or decoded_data.get("sub")
        if not user_id:
            return None
        try:
            user = User.objects.get(id=user_id)
            return user
        except ObjectDoesNotExist:
            return None
    except Exception:
        return None
