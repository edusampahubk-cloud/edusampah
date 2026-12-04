# Images are built here (never on the Pi) and shipped with docker save | ssh docker load.
PI       ?= myrpi@192.168.1.222
PI_DIR   ?= docker/edusampah
TAG      ?= $(shell git rev-parse --short HEAD)
PLATFORM ?= linux/arm64
IMAGES    = edusampah-backend:$(TAG) edusampah-web:$(TAG)

.PHONY: dev test build ship deploy local

dev: ## backend on :8095 + vite dev server
	cd backend && go run . serve --http=127.0.0.1:8095 --dir=./pb_data & \
	cd frontend && npm run dev

test:
	cd backend && go test ./...
	cd frontend && npm run check

build:
	docker buildx build --platform $(PLATFORM) -t edusampah-backend:$(TAG) --load backend/
	docker buildx build --platform $(PLATFORM) -t edusampah-web:$(TAG) -f frontend/Dockerfile --load .

ship:
	docker save $(IMAGES) | gzip | ssh $(PI) 'gunzip | docker load'
	ssh $(PI) 'mkdir -p $(PI_DIR)'
	scp deploy/docker-compose.yml $(PI):$(PI_DIR)/docker-compose.yml

deploy:
	ssh $(PI) 'cd $(PI_DIR) && EDUSAMPAH_TAG=$(TAG) docker compose up -d && echo EDUSAMPAH_TAG=$(TAG) > .env'

# Local compose test with native images and a scratch data dir.
local:
	$(MAKE) build PLATFORM=linux/amd64
	mkdir -p /tmp/edusampah-data && chmod 777 /tmp/edusampah-data
	EDUSAMPAH_TAG=$(TAG) EDUSAMPAH_DATA=/tmp/edusampah-data docker compose -f deploy/docker-compose.yml up -d
