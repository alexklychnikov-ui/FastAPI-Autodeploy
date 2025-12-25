import os


class Settings:
    """
    Глобальные настройки приложения.
    
    APP_VERSION используется:
    - В FastAPI app (app/main.py)
    - В Docker образах (Makefile, docker-compose.yml)
    - В PowerShell скриптах (push-image.ps1, upload-to-registry.ps1)
    
    Чтобы изменить версию, обновите APP_VERSION в env.txt или переменной окружения.
    """
    app_name: str = os.getenv("APP_NAME", "FastAPI App")
    app_version: str = os.getenv("APP_VERSION", "1.0.1")
    debug: bool = os.getenv("DEBUG", "False").lower() == "true"
    host: str = os.getenv("HOST", "0.0.0.0")
    port: int = int(os.getenv("PORT", "8000"))


settings = Settings()

