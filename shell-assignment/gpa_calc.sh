#!/bin/bash
read -p "Sub 1 marks: " m1
read -p "Sub 2: " m2
read -p "Sub 3: " m3
avg=$(echo "scale=2; ($m1+$m2+$m3)/3" | bc)
echo "Ave: $avg"
if (( $(echo "$avg >= 80" | bc -l) )); then
  echo "Grade: A+"
elif (( $(echo "$avg >= 60" | bc -l) )); then
  echo "Grade: B"
else
  echo "Grade: Fail"
fi


