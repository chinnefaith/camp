#!/usr/bin/env bash
# Render start command. Runs on every boot/restart; every step is safe to repeat.
set -e

python manage.py migrate --noinput
python manage.py bootstrap
python manage.py shell -c "import os; from django.contrib.auth.models import User; [(u.set_password(os.environ[k]), u.save()) for n,k in [('admin_demo','ADMIN_PASSWORD'),('operator_demo','OPERATOR_PASSWORD'),('guide_demo','GUIDE_PASSWORD')] if os.getenv(k) for u in User.objects.filter(username=n)]"

export GUNICORN_BIND="0.0.0.0:${PORT:-8000}"
exec gunicorn -c gunicorn.conf.py config.asgi:application