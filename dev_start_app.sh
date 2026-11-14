#!/bin/sh
set -e

if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi

bundle exec rake db:migrate
bundle exec ruby app.rb -p "$PORT" -o 0.0.0.0
