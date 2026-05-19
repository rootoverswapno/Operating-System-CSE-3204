#!/bin/bash
num=$((RANDOM % 20 + 1))
c=0

while true
do
  read -p "Guess num: " g
  c=$((c + 1))

  if [ $g -gt $num ]
  then
    echo "Too high"
  elif [ $g -lt $num ]
  then
    echo "Too low"
  else
    echo "Success"
    echo "Attempts: $c"
    break
  fi
done

