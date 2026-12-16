
DECLARE @ArticuloAProcesar TABLE (
	Codigo nvarchar(30) PRIMARY KEY 
);
insert into @ArticuloAProcesar (Codigo)
	SELECT DISTINCT value FROM OPENJSON(@CodArticulo)


SELECT * FROM KLK_SAP_ARTICULO_BEBIDAS where CodArticulo in (select Codigo from @ArticuloAProcesar)
SELECT * FROM KLK_SAP_ARTICULO_COMPONENTES where CodArticulo in (select Codigo from @ArticuloAProcesar)
SELECT * FROM KLK_SAP_ARTICULO_EXTRAS where CodArticulo in (select Codigo from @ArticuloAProcesar)
SELECT * FROM KLK_SAP_ARTICULO_QUITAR where CodArticulo in (select Codigo from @ArticuloAProcesar)
SELECT * FROM KLK_SAP_ARTICULO_SUBCOMPONENTES where CodArticulo in (select Codigo from @ArticuloAProcesar)
SELECT * FROM KLK_SAP_ARTICULO_TAMANNOS where CodArticulo in (select Codigo from @ArticuloAProcesar)
SELECT * FROM KLK_SAP_ARTICULO_TIPO where CodArticulo in (select Codigo from @ArticuloAProcesar)


SELECT * FROM KLK_MENU_ITEMS where CodArticulo in (select Codigo from @ArticuloAProcesar) and CodSucursal = @CodSucursal
SELECT * FROM KLK_MENU_ITEMS_AGRANDAR where IdAgrandar in (SELECT IdAgrandar FROM KLK_MENU_ITEMS where CodArticulo in (select Codigo from @ArticuloAProcesar)) and CodSucursal = @CodSucursal
SELECT * FROM KLK_MENU_ITEMS_BEBIDAS where CodArticulo in (select Codigo from @ArticuloAProcesar) and CodSucursal = @CodSucursal
SELECT * FROM KLK_MENU_ITEMS_COMPONENTES where CodArticulo in (select Codigo from @ArticuloAProcesar) and CodSucursal = @CodSucursal
SELECT * FROM KLK_MENU_ITEMS_EXTRAS where CodArticulo in (select Codigo from @ArticuloAProcesar) and CodSucursal = @CodSucursal
SELECT * FROM KLK_MENU_ITEMS_QUITAR where CodArticulo in (select Codigo from @ArticuloAProcesar)
SELECT * FROM KLK_MENU_ITEMS_SUBCOMPONENTES where CodArticulo in (select Codigo from @ArticuloAProcesar) and CodSucursal = @CodSucursal
SELECT * FROM KLK_MENU_ITEMS_TAMANNOS where CodArticulo in (select Codigo from @ArticuloAProcesar) and CodSucursal = @CodSucursal
SELECT * FROM KLK_MENU_ITEMS_TIPO where CodArticulo in (select Codigo from @ArticuloAProcesar) and CodSucursal = @CodSucursal