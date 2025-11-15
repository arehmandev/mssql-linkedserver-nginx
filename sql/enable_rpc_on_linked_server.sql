-- enable_rpc_on_linked_server.sql
-- Enables RPC, RPC OUT and data access on the linked server `mssql2_proxy` from mssql1

-- Enable RPC and RPC OUT and data access
EXEC sp_serveroption @server=N'mssql2_proxy', @optname=N'rpc', @optvalue=N'true';
GO
EXEC sp_serveroption @server=N'mssql2_proxy', @optname=N'rpc out', @optvalue=N'true';
GO
EXEC sp_serveroption @server=N'mssql2_proxy', @optname=N'data access', @optvalue=N'true';
GO

-- Verify options
SELECT ss.name, srv.options, ss.is_linked
FROM sys.servers ss
JOIN sys.server_options srv ON ss.server_id = srv.server_id
WHERE ss.name = N'mssql2_proxy';
GO

-- Also show sp_helpserver output (informational)
EXEC sp_helpserver N'mssql2_proxy';
GO
