#!/bin/bash

if [ $1 -gt 10 ]; then
    echo "Number is greater then 10"
elif [ $1 -eq 10 ]; then
   echo  "Number are all equal"
else
   echo "Less then 10"
fi
