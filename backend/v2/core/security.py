
from fastapi import Request, HTTPException, Header, Depends
from firebase_admin import auth
from slowapi import Limiter
from slowapi.util import get_remote_address

def get_user_id_or_ip(request: Request):
    auth_header = request.headers.get("Authorization")
    if auth_header and auth_header.startswith("Bearer "):
        token = auth_header.split("Bearer ")[1]
        try:
            decoded_token = auth.verify_id_token(token)
            return decoded_token.get('uid')
        except:
            pass
    return get_remote_address(request)

limiter = Limiter(key_func=get_user_id_or_ip)

def verify_token(authorization: str = Header(None)):
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Unauthorized: Missing or invalid token")
    token = authorization.split("Bearer ")[1]
    try:
        decoded_token = auth.verify_id_token(token)
        return decoded_token['uid']
    except Exception as e:
        raise HTTPException(status_code=401, detail=f"Unauthorized: {str(e)}")
