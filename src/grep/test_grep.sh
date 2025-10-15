#!/bin/bash

GREEN="\033[0;32m"
RED="\033[0;31m"
NC="\033[0m"

S21_GREP=./s21_grep
SYS_GREP=$(which grep)

TEST_FILES=("file1.txt" "file2.txt")
PATTERN_FILE="patterns.txt"


echo -e "Hello world\nHELLO line\nhello again school21" > file1.txt
echo -e "Random text\nAnother hello\nNothing" > file2.txt
echo -e "" > emptyfile.txt
echo -e "hello\nworld" > $PATTERN_FILE

SUCCESS=0
FAIL=0

run_test() {
  local desc="$1"
  shift
  $S21_GREP "$@" > s21_output.txt 2>s21_error.txt
  local s21_exit=$?
  $SYS_GREP "$@" > sys_output.txt 2>sys_error.txt
  local sys_exit=$?

  if [ $s21_exit -eq $sys_exit ] && diff -u s21_output.txt sys_output.txt > /dev/null && diff -u s21_error.txt sys_error.txt > /dev/null; then
    echo -e "${GREEN}✅ $desc${NC}"
    ((SUCCESS++))
  else
    echo -e "${RED}❌ $desc${NC}"
    echo "Различия в stdout:"
    diff -u s21_output.txt sys_output.txt
    echo "Различия в stderr:"
    diff -u s21_error.txt sys_error.txt
    echo "Код возврата s21_grep: $s21_exit"
    echo "Код возврата grep: $sys_exit"
    ((FAIL++))
  fi

  rm -f s21_output.txt sys_output.txt s21_error.txt sys_error.txt
}

# Базовые тесты с одним файлом
run_test "-e hello file1.txt" -e hello file1.txt
run_test "-i hello file1.txt" -i hello file1.txt
run_test "-v hello file1.txt" -v hello file1.txt
run_test "-c hello file1.txt" -c hello file1.txt
run_test "-n hello file1.txt" -n hello file1.txt
run_test "-h hello file1.txt" -h hello file1.txt
run_test "-l hello file1.txt" -l hello file1.txt

# Комбинации флагов с одним файлом
run_test "-in hello file1.txt" -in hello file1.txt
run_test "-cv hello file1.txt" -cv hello file1.txt
run_test "-cn hello file1.txt" -cn hello file1.txt
run_test "-lv hello file1.txt" -lv hello file1.txt
run_test "-nv hello file1.txt" -nv hello file1.txt
run_test "-cnh hello file1.txt" -cnh hello file1.txt

# Тесты с несколькими файлами
run_test "-e hello file1.txt file2.txt" -e hello file1.txt file2.txt
run_test "-c hello file1.txt file2.txt" -c hello file1.txt file2.txt
run_test "-n hello file1.txt file2.txt" -n hello file1.txt file2.txt
run_test "-iv hello file1.txt file2.txt" -iv hello file1.txt file2.txt
run_test "-cv hello file1.txt file2.txt" -cv hello file1.txt file2.txt
run_test "-cn hello file1.txt file2.txt" -cn hello file1.txt file2.txt
run_test "-lv hello file1.txt file2.txt" -lv hello file1.txt file2.txt

# Специальные случаи
run_test "-e "" file1.txt" -e "" file1.txt
run_test "-e [0-9] file1.txt" -e "[0-9]" file1.txt
run_test "-e [0-9] -e "[abc]" -i -n file1.txt file2.txt" -e "[0-9]" -e "[abc]" -i -n file1.txt file2.txt
run_test "-f emptyfile.txt file1.txt" -f emptyfile.txt file1.txt
run_test "-f patterns.txt file1.txt" -f patterns.txt file1.txt
run_test "-f patterns.txt file1.txt file2.txt" -f patterns.txt file1.txt file2.txt
run_test "-i -f patterns.txt file1.txt" -i -f patterns.txt file1.txt

#run_test "-fail file emptyfile.txt file1.txt" -f file1.txt file

rm -f file1.txt file2.txt $PATTERN_FILE

echo -e "\n${GREEN}Успешных: $SUCCESS${NC}"
echo -e "${RED}Неуспешных: $FAIL${NC}"

[ $FAIL -eq 0 ] && echo -e "\n${GREEN}Все тесты пройдены успешно" || echo -e "\n${RED}Найдены ошибки!"

exit $FAIL