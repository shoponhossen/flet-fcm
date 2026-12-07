from typing import Any, Callable, Optional
import flet as ft

@ft.control("FletFcm")
class FletFcm(ft.LayoutControl):
    """
    FletFcm Control for Firebase Cloud Messaging (FCM).
    Handles foreground, background, and terminated notifications.
    """

    value: Optional[str] = None
    on_fcm_token: Optional[ft.EventHandler[Any]] = None
    on_fcm_message: Optional[ft.EventHandler[Any]] = None

    def __init__(
        self,
        value: Optional[str] = None,
        on_fcm_token: Optional[Callable[..., Any]] = None,
        on_fcm_message: Optional[Callable[..., Any]] = None,
        ref: Optional[ft.Ref] = None,
        key: Optional[str] = None,
        width: Optional[float] = None,
        height: Optional[float] = None,
        left: Optional[float] = None,
        top: Optional[float] = None,
        right: Optional[float] = None,
        bottom: Optional[float] = None,
        expand: Optional[int | bool] = None,
        col: Optional[dict | int] = None,
        opacity: Optional[float] = None,
        visible: Optional[bool] = None,
        disabled: Optional[bool] = None,
        tooltip: Optional[str] = None,
        data: Any = None,
    ):
        super().__init__(
            ref=ref,
            key=key,
            width=width,
            height=height,
            left=left,
            top=top,
            right=right,
            bottom=bottom,
            expand=expand,
            col=col,
            **({"opacity": opacity} if opacity is not None else {}),
            **({"visible": visible} if visible is not None else {}),
            **({"disabled": disabled} if disabled is not None else {}),
            tooltip=tooltip,
            data=data,
        )
        self.value = value
        self.on_fcm_token = on_fcm_token
        self.on_fcm_message = on_fcm_message
