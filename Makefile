BACKEND  := ../LMS-Mindtech-Backend
FRONTEND := ../LMS-Mindtech-Frontend
COMPOSE  := docker compose --env-file .env.development -f docker-compose.dev.yml

.PHONY: setup install up down logs migrate seed dev dev-api dev-web dev-landing test

setup:
	test -f .env.development || cp .env.development.example .env.development
	test -f $(BACKEND)/.env || cp $(BACKEND)/.env.example $(BACKEND)/.env

install: setup
	cd $(BACKEND) && npm install
	cd $(FRONTEND) && npm install

up: setup
	$(COMPOSE) up -d --wait

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f

migrate:
	cd $(BACKEND) && npm run migrate

seed:
	cd $(BACKEND) && npm run seed

dev:
	$(MAKE) -j3 dev-api dev-web dev-landing

dev-api:
	cd $(BACKEND) && npm run dev

dev-web:
	cd $(FRONTEND) && npm run dev:web

dev-landing:
	cd $(FRONTEND) && npm run dev:landing

test:
	cd $(BACKEND) && npm test
	cd $(FRONTEND) && npm test

PROD := docker compose --env-file .env.production -f docker-compose.prod.yml

.PHONY: prod-up prod-down prod-logs backup

prod-up:
	$(PROD) up -d --build --wait

prod-down:
	$(PROD) down

prod-logs:
	$(PROD) logs -f

backup:
	sh scripts/backup.sh
