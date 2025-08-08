#!/bin/sh
conf_file="./config200G"

if [ ! -e "${conf_file}" ]
then 
    echo "No configuration file ${conf_file}, edit it first!"
    exit 1
else 
    source $conf_file
fi

# Below are Lua script path and its commands, do not revise it unless you are customizing your own script
LUA_SCRIPT_PATH="/usr/local/share/sysbench/oltp_read_only.lua" 
SB_CMD="prepare"            # Sysbench command

if [ $TABLE_NUMS -lt 0 ] 
then
    echo "Table nums must greater than 0."
elif [ $TABLE_NUMS -eq 1 ] 
then
    echo "Create table sbtest1 in ${DB_NAME}."
else
    echo "Create table sbtest1 to sbtest${TABLE_NUMS} in ${DB_NAME}."
fi

sysbench --db-driver=${DB_DRIVER} --mysql-user=${DB_USER} --mysql-password=${DB_PASSWORD} \
--mysql-host=${DB_HOST} --mysql-port=${DB_PORT} --mysql-db=${DB_NAME} \
--mysql-storage-engine=${DB_ENGINE} --table_size=${TABLE_SIZE} --tables=${TABLE_NUMS} --rand-type=${DB_RAND} \
${LUA_SCRIPT_PATH} ${SB_CMD} >gen_data.log 2>&1
