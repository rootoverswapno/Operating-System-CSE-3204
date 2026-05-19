#!/bin/bash
if [ "$1" = "add" ]; then
echo "[ ] $2" >> todo.txt
echo "Task Added"
elif [ "$1" = "list" ]; then
cat -n todo.txt
elif [ "$1" = "done" ]; then
sed -i "${2}s/\[ \]/[x]/" todo.txt
echo "nice job"
elif [ "$1" = "clear" ]; then
>todo.txt
echo "Todo list cleared"
elif [ "$1" = "search" ]; then
grep "$2" todo.txt
else
echo "wrong command"
fi
