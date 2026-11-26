DECLARE @ListaAProcesar TABLE (
	[CodLista] NVARCHAR(50) PRIMARY KEY
);

INSERT INTO @ListaAProcesar
SELECT [CodLista]
FROM [KLK_LISTA_MATERIALES_HDR]
WHERE FechaModificacion > @FechaModificacion;

SELECT [CodLista]
      ,[NomLista]
      ,[TipoLista]
      ,[Prefabricada]
      ,[FechaCreacion]
      ,[FechaModificacion]
      ,[Comentario]
      ,[UsuarioCreacion]
      ,[UsuarioModificacion]
FROM [KLK_LISTA_MATERIALES_HDR]
WHERE [CodLista] IN (SELECT [CodLista] FROM @ListaAProcesar);

SELECT [CodLista]
      ,[NumLinea]
      ,[CodArticulo]
      ,[Cantidad]
      ,[UndM]
      ,[Necesario]
      ,[CodListaArtAlt]
FROM [KLK_LISTA_MATERIALES_LINE]
WHERE [CodLista] IN (SELECT [CodLista] FROM @ListaAProcesar);
