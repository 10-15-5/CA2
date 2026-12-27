CREATE DATABASE IF NOT EXISTS productdb;
CREATE DATABASE IF NOT EXISTS coupondb;

GRANT ALL PRIVILEGES ON productdb.* TO 'appuser'@'%';
GRANT ALL PRIVILEGES ON coupondb.* TO 'appuser'@'%';