#!/bin/bash

read -p "Enter a num: " n

if [ $n -lt 0 ]
then
  echo "Error"
  exit
fi

f=1
i=1

while [ $i -le $n ]
do
  f=$((f * i))
  i=$((i + 1))
done

echo "Fac: $f"

