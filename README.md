# Sysbench Test Scripts  
Here are some useful shell scripts to test TenDB and MySQL using Sysbench.  
Note that we are using Sysbench Version 1.1, some scripts cannot be executed on Version 0.x.  



## Sysbench

Download source from GitHub https://github.com/akopytov/sysbench Version 1.1

Prerequisites:

+   MySQL library (from `mysql/lib`)
+   mysql-devel (can be installed by `yum install mysql-devel`)

Install Steps

``` shell
chmod +x ./autogen.sh
./autogen.sh
chmod +x ./configure
./configure
make -j
make install
```



## Standard Tests  

Scripts under this folder are using standard Sysbench Lua scripts to test TenDB and MySQL, which means it can only execute certain `create table`, `insert`, `update`, `select`, `delete` clauses that Sysbench specifies.



## Custom Tests

Scripts under this folder are used to execute certain SQL clause we preset by using some Sysbench APIs.



## Server Monitors

The script `server_cpu_monitor.sh` and `server_io_monitor` should be executed on the MySQL Server, they respectively record `%CPU` from `top | grep -w "mysqld"` and `%UTIL` from `iostat -x | grep -w "sda"` by a specific interval, and output results into `$res_fname`s.  

Example Result: (combine two monitors)

| TIME | %CPU  | %UTIL |
| ---- | ----- | ----- |
| 20s  | 108.0 | 20.40 |
| 40s  | 103.6 | 13.60 |
| 60s  | 123.4 | 7.60  |
| 80s  | 92.2  | 3.20  |
| ...  | ...   | ...   |



## Get started

| Steps                         | Server                     | Client                    |
| ----------------------------- | -------------------------- | :------------------------ |
| Install phase                 | install MySQL              | install Sysbench          |
| Start Mysqld                  | Start mysqld               |                           |
| Create test db(schema)        | create database [test_db]  |                           |
| Create Remote user            | create user xxx            |                           |
| Grant privileges              | grant xxx                  |                           |
| Test login and privileges     |                            | mysql -u -h -P -p         |
| Edit configurations           | Configure on "config"      | Configure on "config"     |
| Generate data for tests       |                            | sh generate_data.sh &     |
| Run tests                     | sh server_cpu_monitor.sh & | sh oltp_point_select.sh & |
|                               | sh server_io_monitor.sh &  | start other test shells & |
|                               |                            | ...                       |
| Get relax and wait tests end  | [running shells]           | [running shells]          |
| Analyze and format results    | python3 merge_logs.py      | python3 analyzer.py       |
| Generate scatters in MS Excel | get ***.xlsx               | get ***.xlsx              |

please note that 

1.  If the number of threads is too great (e.g. greater or equal than 2000), the mysql server would be shutdown because of the lack of `max_prepared_stmt_count`. In this case, you should manually adjust the variable. `set global variable max_prepared_stmt_count = 40000` or greater.
2.  You should manually merge server's result (cpu and io utility information) and client's result (qps and r/w/o information) 

