# FastAPI Test Application

Тестовое FastAPI приложение с поддержкой Docker и автоматической загрузки в приватный реестр.

## 📋 Содержание

- [Возможности](#возможности)
- [Требования](#требования)
- [Установка](#установка)
- [Конфигурация](#конфигурация)
- [Запуск](#запуск)
- [Docker](#docker)
- [Makefile команды](#makefile-команды)
- [Структура проекта](#структура-проекта)
- [API Endpoints](#api-endpoints)

## ✨ Возможности

- ⚡ FastAPI фреймворк
- 🐳 Docker и Docker Compose поддержка
- 🔧 Централизованная конфигурация через переменные окружения
- 📦 Готовые Makefile команды для сборки и деплоя
- 🚀 PowerShell скрипты для работы с Docker реестром
- 🔄 CORS middleware настроен
- 💚 Health check эндпоинт

## 📦 Требования

- Python 3.11+
- Docker (опционально)
- Make (опционально, для использования Makefile)
- PowerShell (для скриптов загрузки образов)

## 🚀 Установка

### Локальная установка

1. Клонируйте репозиторий:
```bash
git clone <repository-url>
cd FastAPI
```

2. Создайте виртуальное окружение:
```bash
python -m venv venv
venv\Scripts\activate  # Windows
```

3. Установите зависимости:
```bash
pip install -r requirements.txt
```

## ⚙️ Конфигурация

Все настройки приложения хранятся в файле `env.txt`:

```env
APP_NAME=FastAPI App
APP_VERSION=1.0.1
DEBUG=False
HOST=0.0.0.0
PORT=8000
```

### Важно о версионировании

Версия приложения (`APP_VERSION`) используется во всех частях проекта:
- В FastAPI приложении (OpenAPI документация)
- В тегах Docker образов
- В docker-compose конфигурации
- В PowerShell скриптах

**Для изменения версии достаточно обновить только `APP_VERSION` в файле `env.txt`**

## 🏃 Запуск

### Способ 1: Через run.py (рекомендуется)

```bash
python run.py
```

### Способ 2: Через uvicorn напрямую

```bash
uvicorn app.main:app --reload
```

### Способ 3: Через Makefile

```bash
make run
```

Приложение будет доступно по адресу: http://localhost:8000

- API документация (Swagger): http://localhost:8000/docs
- ReDoc документация: http://localhost:8000/redoc

## 🐳 Docker

### Сборка образа

```bash
docker build -t fastapi-test-app:1.0.1 .
```

### Запуск контейнера

```bash
docker run -p 8000:8000 fastapi-test-app:1.0.1
```

### Docker Compose

```bash
docker-compose up -d
```

Остановка:
```bash
docker-compose down
```

## 🛠️ Makefile команды

Проект включает Makefile с готовыми командами для упрощения работы:

### Локальная разработка
```bash
make run              # Запустить приложение локально с hot-reload
make clean            # Очистить временные файлы и кэш
```

### Docker команды
```bash
make build            # Собрать Docker образ
make run-docker       # Запустить приложение в Docker
make tag              # Тегировать образ для реестра
make push             # Отправить образ в реестр
make bp               # Build + Push (сборка и отправка в один шаг)
make docker-login     # Вход в Docker реестр
```

### Docker Compose команды
```bash
make compose-up       # Запустить через docker-compose
make compose-down     # Остановить docker-compose
make compose-logs     # Показать логи
make compose-restart  # Перезапустить контейнеры
```

### Справка
```bash
make help             # Показать все доступные команды
```

## 📂 Структура проекта

```
FastAPI/
├── app/
│   ├── __init__.py
│   ├── main.py              # Основное приложение FastAPI
│   ├── config.py            # Конфигурация и настройки
│   └── routes/
│       ├── __init__.py
│       ├── api.py           # API endpoints
│       └── health.py        # Health check endpoint
├── venv/                    # Виртуальное окружение
├── .dockerignore
├── .gitignore
├── docker-compose.yml       # Docker Compose конфигурация
├── Dockerfile               # Docker образ
├── env.txt                  # Переменные окружения
├── Makefile                 # Make команды
├── push-image.ps1           # Скрипт сохранения образа
├── upload-to-registry.ps1   # Скрипт загрузки в реестр
├── requirements.txt         # Python зависимости
├── run.py                   # Скрипт запуска приложения
└── README.md               # Этот файл
```

## 🔌 API Endpoints

### Root
```http
GET /
```
Возвращает приветственное сообщение и версию приложения.

**Ответ:**
```json
{
  "message": "Welcome to FastAPI App",
  "version": "1.0.1"
}
```

### Health Check
```http
GET /health
```
Проверка работоспособности приложения.

**Ответ:**
```json
{
  "status": "ok"
}
```

### API v1

#### Получить список items
```http
GET /api/v1/items
```

**Ответ:**
```json
{
  "items": []
}
```

#### Создать item
```http
POST /api/v1/items
```

**Тело запроса:**
```json
{
  "name": "string",
  "description": "string",
  "price": 0.0
}
```

**Ответ:**
```json
{
  "message": "Item created",
  "item": {
    "name": "string",
    "description": "string",
    "price": 0.0
  }
}
```

## 🔧 Настройка Docker Registry

**⚠️ Безопасность:**
- Никогда не коммитьте реальные пароли в репозиторий
- Используйте переменные окружения для чувствительных данных
- Файл `registry.env` добавлен в `.gitignore` и не будет закоммичен
- Для продакшена используйте secrets management (Docker Secrets, Kubernetes Secrets и т.д.)

### Способ 1: Файл конфигурации (рекомендуется)

1. Скопируйте пример файла:
```bash
copy registry.env.example registry.env
```

2. Отредактируйте `registry.env` и укажите свои данные:
```env
REGISTRY_USERNAME=admin
REGISTRY_PASSWORD=your_secure_password
REGISTRY_HOST=your-registry-host:443
```

3. Загрузите переменные перед использованием Make команд:
```powershell
# Windows PowerShell
Get-Content registry.env | ForEach-Object {
    if ($_ -match '^([^=]+)=(.*)$') {
        Set-Item -Path "env:$($matches[1])" -Value $matches[2]
    }
}

make docker-login
```

### Способ 2: Переменные окружения

Установите переменные окружения перед запуском команд:

```powershell
# Windows PowerShell
$env:REGISTRY_USERNAME="admin"
$env:REGISTRY_PASSWORD="your_secure_password"
$env:REGISTRY_HOST="your-registry-host:443"

make docker-login
```

### PowerShell скрипты для работы с реестром

#### push-image.ps1
Сохраняет Docker образ в файл `.tar` для ручной передачи на сервер.

```powershell
.\push-image.ps1
```

#### upload-to-registry.ps1
Автоматически загружает образ на удалённый сервер через SSH и пушит в реестр.

**Перед использованием настройте:**
```powershell
$SSH_USER = "root"
$SSH_HOST = "89.111.153.128"
$SSH_PORT = "22"
```

Запуск:
```powershell
.\upload-to-registry.ps1
```

## 📝 Разработка

### Добавление новых endpoints

1. Создайте новый роутер в `app/routes/`
2. Импортируйте и подключите роутер в `app/main.py`:

```python
from app.routes import new_router

app.include_router(new_router.router, prefix="/api/v1", tags=["new"])
```

### Изменение версии приложения

Просто обновите `APP_VERSION` в файле `env.txt`:

```env
APP_VERSION=1.0.2
```

Версия автоматически обновится во всех компонентах проекта:
- FastAPI OpenAPI документация
- Docker образы
- Docker compose
- PowerShell скрипты

## 🤝 Вклад в проект

1. Fork проекта
2. Создайте feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit изменения (`git commit -m 'Add some AmazingFeature'`)
4. Push в branch (`git push origin feature/AmazingFeature`)
5. Откройте Pull Request

## 📄 Лицензия

Этот проект является тестовым приложением для демонстрации возможностей FastAPI и Docker.

---

**Разработано на Windows 10 Pro** | **FastAPI** | **Docker** | **Python 3.11**

