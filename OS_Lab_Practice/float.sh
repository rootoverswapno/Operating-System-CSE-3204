#!/bin/bash
a=3.5;b=2.5
res=$(echo "$a+$b"|bc -l)
echo "Sum is :$res"

