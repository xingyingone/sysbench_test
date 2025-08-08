#!/bin/sh

timer=0

conf_file="./config"

if [ ! -e "${conf_file}" ]
then 
    echo "No configuration file ${conf_file}, edit it first!"
    exit 1
else 
    source $conf_file
fi

if [ $interval -le 5 ]
then
    echo "In order to test average IO utility, interval must greater than 5 seconds"
    exit 1
fi

if [ ! -e "${res_fname}" ]
then
    touch "${res_fname}"
else
    echo "${res_fname} exists, backup it before."
    exit 1
fi

printf "%10s %10s %10s\n" "TIME" "%CPU" "%UTIL" >> $res_fname
while [ $timer -le $test_time ]; do
    sleep $(($interval-5))"s"
    cpu_percent=$(top -b -n 1 | grep -w "$process_name" | awk '{print $9}')
    io_percent=$(iostat -d -k -x 1 5| grep -w "$disk_name" | awk 'NR==3 {print $14}')
    printf "%9ds %10s %10s\n" \
    $timer $cpu_percent $io_percent >> $res_fname
    timer=$(($timer+$interval))
done 
echo $test_time
