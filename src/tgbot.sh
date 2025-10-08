#!/bin/bash

#CI_ - это префикс для предопределенных переменных в GitLab CI/CD. 
#Эти переменные автоматически создаются и заполняются GitLab во время выполнения pipeline. 
# GITLAB_USER_LOGIN
# CI_PROJECT_NAME
# CI_JOB_STATUS
# CI_PIPELINE_ID

#source /home/renatann/config.conf

BOT_TOKEN=$(grep BOT_TOKEN /home/renatann/config.conf | cut -d'"' -f2)
CHAT_ID=$(grep CHAT_ID /home/renatann/config.conf | cut -d'"' -f2)

if [ "$CI_JOB_STAGE" == "build" ] || [ "$CI_JOB_STAGE" == "style_test" ]; then
    STAGE_TYPE="CI"
else
    STAGE_TYPE="CD"
fi

if [ "$CI_JOB_STATUS" == "success" ]; then
  MESSAGE="✅Проект:$CI_PROJECT_NAME Этап:$STAGE_TYPE: $CI_JOB_NAME успешно завершен"
else
  MESSAGE="❌Проект:$CI_PROJECT_NAME Этап $STAGE_TYPE: $CI_JOB_NAME завершился с ошибкой!"
fi

FULL_URL="https://api.telegram.org/bot${BOT_TOKEN}/sendMessage"

curl "$FULL_URL" \
    -d "chat_id=${CHAT_ID}" \
    -d "text=${MESSAGE}"