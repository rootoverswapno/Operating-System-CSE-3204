#!/bin/bash
echo "Enter you mwrk "
  read mark
if [ $((mark%2)) -eq 0]; then
 echo "Ever Number"
else
 echo "Odd number"
fi
