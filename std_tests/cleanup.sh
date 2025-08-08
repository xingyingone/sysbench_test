#!/bin/sh
DB_DRIVER="mysql"
DB_HOST="9.114.3.156"
DB_PORT=20000
DB_USER="yongxin"
DB_PASSWORD="yongxin123"
DB_NAME="yongxin_test"
DB_ENGINE="innodb"
DB_RAND="uniform"           # random type: including uniform/gaussian/special distribution
TABLE_NUMS=10               # number of tables, must greater than 0
TABLE_SIZE=17000000         # number of rows per table, 40G
# TABLE_SIZE=128000000       number of rows per table, 300G

TEST_MODE="nontrx"          # whether or not to skip transactions
SB_CMD="cleanup"            # Sysbench command

sysbench --db-driver=${DB_DRIVER} --mysql-user=${DB_USER} --mysql-password=${DB_PASSWORD} \
--mysql-host=${DB_HOST} --mysql-port=${DB_PORT} --mysql-db=${DB_NAME} \
--mysql-storage-engine=${DB_ENGINE} --table_size=${TABLE_SIZE} --tables=${TABLE_NUMS} \
--num-threads=16 --test-mode=${TEST_MODE} ${SB_CMD} >clean_up.log 2>&1