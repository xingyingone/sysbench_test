#!/bin/sh

conf_file="./config10G"

if [ ! -e "${conf_file}" ]
then 
    echo "No configuration file ${conf_file}, edit it first!"
    exit 1
else 
    source $conf_file
fi

LOG_DIR="point_select_log10G"   # dir to save outputs
LOG_FILE_NAME="point_select" # prefix of files to save outputs

# Below are Lua script path and its commands, do not revise it unless you are customizing your own script
LUA_SCRIPT_PATH="/usr/local/share/sysbench/oltp_point_select.lua" 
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
# test sql is "SELECT c FROM sbtest%u WHERE id = ?;"                          #
# (select a ordinary column using primary key)                                #
###############################################################################

for thread_pool_oversubscribe in ${thread_pool_oversubscribe_array[@]}; do
mysql -umysql -pmysql -h9.42.2.237 -P25000 -e "set global thread_pool_oversubscribe=$thread_pool_oversubscribe;"
mysql -umysql -pmysql -h9.42.2.227 -P25000 -e "set global thread_pool_oversubscribe=$thread_pool_oversubscribe;"
for thread_num in ${threads_num_array[@]}; do
    echo -e "\n\n"
    echo "thread_num: ${thread_num}"
    echo "Save results into ${LOG_DIR}/${LOG_FILE_NAME}_${thread_num}_${thread_pool_oversubscribe}.log"
    touch "${LOG_DIR}/${LOG_FILE_NAME}_${thread_num}.log"
    sysbench ${LUA_SCRIPT_PATH} --db-driver=${DB_DRIVER} \
    --mysql-user=${DB_USER} --mysql-password=${DB_PASSWORD} \
    --mysql-host=${DB_HOST} --mysql-port=${DB_PORT} --mysql-db=${DB_NAME} \
    --tables=${TABLE_NUMS} --table-size=${TABLE_SIZE} --sum-ranges=${SUM_RANGES} \
    --rand-type=${DB_RAND} --report-interval=${REPORT_INTERVAL} --threads=${thread_num} \
    --percentile=${PERCENTILE_NUM} --time=${SELECT_TEST_TIME} --events=${MAX_REQUEST_NUM} \
    --skip-trx=on \
    ${SB_CMD} >${LOG_DIR}/${LOG_FILE_NAME}_${thread_num}_${thread_pool_oversubscribe}.log 2>&1
    sleep 100
done
done
