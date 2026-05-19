#!/bin/bash
f=$1

while true
do
  if [ ! -e "$f" ]
  then
    msg="$(date) error: $f not found"
    echo "$msg" >&2
    echo "$msg" >> error.log
  else
    echo "Safe"
  fi
  sleep 5
done
