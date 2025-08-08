#!/bin/sh

conf_file="./config10G"

if [ ! -e "${conf_file}" ]
then 
    echo "No configuration file ${conf_file}, edit it first!"
    exit 1
else 
    source $conf_file
fi

LOG_DIR="inplace_index_update10G"   # dir to save outputs
LOG_FILE_NAME="inplace_index_update" # prefix of files to save outputs

# Below are Lua script path and its commands, do not revise it unless you are customizing your own script
LUA_SCRIPT_PATH="/usr/local/share/sysbench/oltp_update_index.lua" 
SB_CMD="run"                # Sysbench command

# test if dir exists
if [ ! -d "${LOG_DIR}" ]
then
    mkdir "${LOG_DIR}"
else
    echo "${LOG_DIR} exists, backup it before."
    exit 1
fi

echo "Results are written into ${LOG_DIR}/${LOG_FILE_NAME}_x.log."

###############################################################################
#                                                                             #
# test sql is "UPDATE sbtest%u SET c = ? WHERE id = ?;"                       #
# (update a ordinary column located by primary key)                           #
###############################################################################

for thread_num in ${threads_num_array[@]}; do
    echo -e "\n\n"
    echo "thread_num: ${thread_num}"
    echo "Save results into ${LOG_DIR}/${LOG_FILE_NAME}_${thread_num}.log"
    touch "${LOG_DIR}/${LOG_FILE_NAME}_${thread_num}.log"
    sysbench ${LUA_SCRIPT_PATH} --db-driver=${DB_DRIVER} \
    --mysql-user=${DB_USER} --mysql-password=${DB_PASSWORD} \
    --mysql-host=${DB_HOST} --mysql-port=${DB_PORT} --mysql-db=${DB_NAME} \
    --tables=${TABLE_NUMS} --table-size=${TABLE_SIZE} --sum-ranges=${SUM_RANGES} \
    --rand-type=${DB_RAND} --report-interval=${REPORT_INTERVAL} --threads=${thread_num} \
    --percentile=${PERCENTILE_NUM} --time=${UPDATE_TEST_TIME} --events=${MAX_REQUEST_NUM} \
    --skip-trx=on \
    ${SB_CMD} >${LOG_DIR}/${LOG_FILE_NAME}_${thread_num}.log 2>&1
    echo "begin to purge"
    bash ../purge.sh
    sleep 5
done
