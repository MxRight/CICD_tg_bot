#!/bin/bash

BOT_TOKEN=$(grep BOT_TOKEN /home/renatann/config.conf | cut -d'"' -f2)
CHAT_ID=$(grep CHAT_ID /home/renatann/config.conf | cut -d'"' -f2)

MESSAGE="✅$CI_PROJECT_NAME:$GITLAB_USER_LOGIN:$CI_PIPELINE_ID Этап CD успешно завершен!"

curl -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" -d chat_id=$CHAT_ID -d text="$MESSAGE"
