from typing import Any, Dict, Optional
import flet as ft

@ft.control("FletFCM")
class FletFCM(ft.Service):
    """
    FletFCM Service for obtaining Firebase Cloud Messaging (FCM) tokens.
    Usage:
        result = await FletFCM().get_fcm_token()
        # Returns: {"success": True/False, "token": "...", "detail": "..."}
    """

    api_key: Optional[str] = None
    app_id: Optional[str] = None
    messaging_sender_id: Optional[str] = None
    project_id: Optional[str] = None
    storage_bucket: Optional[str] = None

    def __init__(
        self,
        api_key: Optional[str] = None,
        app_id: Optional[str] = None,
        messaging_sender_id: Optional[str] = None,
        project_id: Optional[str] = None,
        storage_bucket: Optional[str] = None,
        ref: Optional[ft.Ref] = None,
        key: Optional[str] = None,
        data: Any = None,
    ):
        super().__init__(
            ref=ref,
            key=key,
            data=data,
        )
        self.api_key = api_key
        self.app_id = app_id
        self.messaging_sender_id = messaging_sender_id
        self.project_id = project_id
        self.storage_bucket = storage_bucket

    async def get_fcm_token(self) -> Dict[str, Any]:
        """
        Requests FCM token from the native layer.
        Returns:
            dict: {"success": bool, "token": Optional[str], "detail": str}
        """
        try:
            res = await self.invoke_method("get_fcm_token", {})
            if isinstance(res, dict):
                return {
                    "success": res.get("success", False),
                    "token": res.get("token"),
                    "detail": res.get("detail", "Unknown response from native layer"),
                }
            return {
                "success": False,
                "token": None,
                "detail": f"Invalid response format: {res}",
            }
        except Exception as e:
            return {
                "success": False,
                "token": None,
                "detail": str(e),
            }
