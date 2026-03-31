# ScaffoldingApi + PostgreSQL (pgAdmin)

## 1) Подключение в pgAdmin

Создайте подключение к серверу PostgreSQL с параметрами:

- Host: `localhost`
- Port: `5433`
- Username: `postgres`
- Password: `postgres`

## 2) Создание базы

В pgAdmin создайте БД с именем `scaffolding`.

Или выполните SQL:

```sql
CREATE DATABASE scaffolding;
```

## 3) Настройки проекта

В проекте уже выставлены параметры подключения в `config.json`:

- `db_host=localhost`
- `db_port=5433`
- `db_name=scaffolding`
- `db_user=postgres`
- `db_pass=postgres`

## 4) Запуск проекта

1. Убедитесь, что PostgreSQL-сервер на `localhost:5433` запущен.
2. Убедитесь, что база `scaffolding` существует.
3. Запустите `ScaffoldingApi` из Visual Studio/IIS Express.

Если в базе нет схемы/таблиц, импортируйте структуру из вашего рабочего дампа перед запуском.
