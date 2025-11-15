-- create_and_list_remote_table.sql
-- Runs on mssql1 and uses the linked server `mssql2_proxy` to create a database,
-- create a table on the remote server, insert a row, and list tables on the remote DB.

-- 1) Create database on remote if it does not exist
EXEC('IF DB_ID(''linked_test_db'') IS NULL CREATE DATABASE linked_test_db;') AT mssql2_proxy;
GO

-- 2) Create table on remote if it does not exist
EXEC('USE linked_test_db; IF OBJECT_ID(''dbo.remote_table'') IS NULL CREATE TABLE dbo.remote_table (id INT PRIMARY KEY, val NVARCHAR(200));') AT mssql2_proxy;
GO

-- 3) Insert a test row on remote
EXEC('INSERT INTO linked_test_db.dbo.remote_table (id,val) VALUES (1,''hello from linked server'');') AT mssql2_proxy;
GO

-- 4) List tables in the remote database via OPENQUERY
SELECT * FROM OPENQUERY(mssql2_proxy, 'SELECT TABLE_SCHEMA, TABLE_NAME FROM linked_test_db.INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = ''BASE TABLE''');
GO

-- 5) Select the rows from the remote table via OPENQUERY
SELECT * FROM OPENQUERY(mssql2_proxy, 'SELECT * FROM linked_test_db.dbo.remote_table');
GO
