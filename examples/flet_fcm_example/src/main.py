from typing import Any, Optional
import flet as ft

from flet_fcm import FletFCM


def main(page: ft.Page):
    page.title = "Flet FCM Example"
    page.vertical_alignment = ft.MainAxisAlignment.CENTER
    page.horizontal_alignment = ft.CrossAxisAlignment.CENTER

    token_text = ft.Text("FCM Token: Not requested yet", selectable=True)
    status_text = ft.Text("Status: Ready", size=14)

    async def get_token_click(e: ft.ControlEvent):
        status_text.value = "Status: Requesting FCM token..."
        page.update()

        # Simple usage anywhere without adding controls to UI page!
        fcm = FletFCM()
        result = await fcm.get_fcm_token()

        if result["success"]:
            token = result["token"]
            token_text.value = f"FCM Token: {token}"
            status_text.value = f"Status: {result['detail']}"
        else:
            token_text.value = "FCM Token: Failed"
            status_text.value = f"Status Error: {result['detail']}"
        
        page.update()
        print("FCM Result:", result)

    page.add(
        ft.Column(
            [
                ft.Text("Firebase Cloud Messaging (FCM) Service", size=20, weight=ft.FontWeight.BOLD),
                ft.Container(height=10),
                ft.Text("Foreground, Background & Terminated notifications automatically shown in tray.", size=12, italic=True),
                ft.Container(height=20),
                ft.ElevatedButton(
                    "Get FCM Token",
                    on_click=get_token_click,
                ),
                ft.Container(height=20),
                token_text,
                ft.Container(height=10),
                status_text,
            ],
            alignment=ft.MainAxisAlignment.CENTER,
            horizontal_alignment=ft.CrossAxisAlignment.CENTER,
        )
    )


ft.run(main)
