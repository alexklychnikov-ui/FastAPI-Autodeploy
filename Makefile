# Переменные для Docker реестра
# ВАЖНО: Не храните пароли в репозитории!
# Установите переменные окружения перед использованием:
# $env:REGISTRY_USERNAME="your_username"
# $env:REGISTRY_PASSWORD="your_password"
# $env:REGISTRY_HOST="your-registry-host:port"
REGISTRY_USERNAME ?= 
REGISTRY_PASSWORD ?= 
REGISTRY_HOST ?=
# Версия берётся из переменной окружения или env.txt (по умолчанию 1.0.1)
# Для Windows используется PowerShell команда
APP_VERSION ?= $(shell powershell -Command "$$env:APP_VERSION -or ((Get-Content env.txt -ErrorAction SilentlyContinue | Select-String 'APP_VERSION=(.+)').Matches.Groups[1].Value) -or '1.0.1'")

# Имя образа
IMAGE_NAME = fastapi-test-app
FULL_IMAGE_NAME = $(REGISTRY_HOST)/$(IMAGE_NAME):$(APP_VERSION)

.PHONY: help docker-login build tag push bp run run-docker clean compose-up compose-down compose-logs compose-restart

help:
	@echo "Доступные команды:"
	@echo "  make docker-login    - Вход в Docker реестр"
	@echo "  make build           - Собрать Docker образ"
	@echo "  make tag             - Тегировать образ для реестра"
	@echo "  make push            - Отправить образ в реестр"
	@echo "  make bp              - Build + Push (сборка и отправка)"
	@echo "  make run             - Запустить приложение локально"
	@echo "  make run-docker      - Запустить приложение в Docker"
	@echo "  make compose-up      - Запустить через docker-compose"
	@echo "  make compose-down    - Остановить docker-compose"
	@echo "  make compose-logs    - Показать логи docker-compose"
	@echo "  make compose-restart - Перезапустить docker-compose"
	@echo "  make clean           - Очистить временные файлы"

# Команда для входа в Docker реестр
docker-login:
	@echo "Вход в Docker реестр..."
	@echo $(REGISTRY_PASSWORD) | docker login $(REGISTRY_HOST) -u $(REGISTRY_USERNAME) --password-stdin

# Команда для сборки docker образа
build:
	@echo "Сборка Docker образа..."
	docker build -t $(IMAGE_NAME):$(APP_VERSION) -t $(IMAGE_NAME):latest .
	@echo "Образ собран: $(IMAGE_NAME):$(APP_VERSION)"
	@echo "Образ собран: $(IMAGE_NAME):latest"

# Команда для тегирования образа
tag:
	@echo "Тегирование образа для реестра..."
	docker tag $(IMAGE_NAME):$(APP_VERSION) $(FULL_IMAGE_NAME)
	docker tag $(IMAGE_NAME):latest $(REGISTRY_HOST)/$(IMAGE_NAME):latest
	@echo "Образ помечен как: $(FULL_IMAGE_NAME)"
	@echo "Образ помечен как: $(REGISTRY_HOST)/$(IMAGE_NAME):latest"

# Команда для отправки образа в реестр
push:
	@echo "Отправка образа в реестр..."
	docker push $(FULL_IMAGE_NAME)
	docker push $(REGISTRY_HOST)/$(IMAGE_NAME):latest
	@echo "Образ отправлен в реестр: $(FULL_IMAGE_NAME)"
	@echo "Образ отправлен в реестр: $(REGISTRY_HOST)/$(IMAGE_NAME):latest"

# Основная команда bp (build and push)
bp: docker-login build tag push
	@echo "Сборка и отправка завершена!"
	@echo "Образ доступен по адресу: $(FULL_IMAGE_NAME)"

# Команда для локального запуска
run:
	@echo "Запуск приложения локально..."
	uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

# Команда для запуска в Docker
run-docker:
	@echo "Запуск приложения в Docker..."
	docker run -p 8000:8000 $(IMAGE_NAME):$(APP_VERSION)

# Команды для docker-compose
compose-up:
	@echo "Запуск приложения через docker-compose..."
	docker-compose up -d
	@echo "Приложение запущено! Доступно по адресу: http://localhost:8000"

compose-down:
	@echo "Остановка docker-compose..."
	docker-compose down

compose-logs:
	@echo "Логи docker-compose:"
	docker-compose logs -f

compose-restart:
	@echo "Перезапуск docker-compose..."
	docker-compose restart

# Команда для очистки
clean:
	@if exist __pycache__ rmdir /s /q __pycache__
	@if exist app\__pycache__ rmdir /s /q app\__pycache__
	@if exist app\routes\__pycache__ rmdir /s /q app\routes\__pycache__
	@if exist .pytest_cache rmdir /s /q .pytest_cache
	@for /r %%i in (*.pyc) do @del "%%i" 2>nul
	@echo "Очистка завершена"

