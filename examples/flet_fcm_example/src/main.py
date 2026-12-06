from typing import Any, Optional
import flet as ft

from flet_fcm import FletFcm


def main(page: ft.Page):
    page.title = "Flet FCM Example"
    page.vertical_alignment = ft.MainAxisAlignment.CENTER
    page.horizontal_alignment = ft.CrossAxisAlignment.CENTER

    token_text = ft.Text("FCM Token: Waiting for permission...", selectable=True)
    msg_text = ft.Text("Last Message: None", size=14)

    def on_token(e: ft.ControlEvent):
        token = e.data.get("token") if isinstance(e.data, dict) else ""
        token_text.value = f"FCM Token: {token}"
        page.update()
        print(f"FCM Token received: {token}")

    def on_message(e: ft.ControlEvent):
        data = e.data if isinstance(e.data, dict) else {}
        title = data.get("title", "")
        body = data.get("body", "")
        state = data.get("state", "")
        msg_text.value = f"[{state.upper()}] {title}: {body}"
        page.update()
        print(f"FCM Notification received ({state}): {title} - {body}")

    page.add(
        ft.Column(
            [
                ft.Text("Firebase Cloud Messaging (FCM) Integration", size=20, weight=ft.FontWeight.BOLD),
                ft.Container(height=20),
                FletFcm(
                    on_fcm_token=on_token,
                    on_fcm_message=on_message,
                ),
                ft.Container(height=20),
                token_text,
                ft.Container(height=10),
                msg_text,
                ft.Container(height=30),
                ft.Text("Django Backend Integration Note:", weight=ft.FontWeight.BOLD),
                ft.Text("Send FCM notifications from your Django backend using firebase-admin SDK or FCM HTTP v1 API targeting this device's token.", size=12, italic=True),
            ],
            alignment=ft.MainAxisAlignment.CENTER,
            horizontal_alignment=ft.CrossAxisAlignment.CENTER,
        )
    )


ft.run(main)
