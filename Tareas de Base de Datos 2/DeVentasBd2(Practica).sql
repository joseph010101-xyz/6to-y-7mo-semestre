create database Venta_productos
use Venta_productos

create table Producto(
id_producto int primary key,
Descripcion varchar(50) not null,
precio float not null
);

create table Almacen(
id_almacen int primary key,
nombre varchar(20) not null
);

create table ProductoAlm(
id_producto int,
id_almacen int,
stock int not null,
primary key(id_producto, id_almacen),
foreign key(id_producto) references Producto(id_producto),
foreign key(id_almacen) references Almacen(id_almacen)
);

create table Cliente(
id_cliente int primary key,
telefono int not null,
direccion varchar(30),
ci int not null,
nombre varchar(20) not null,
apellidos varchar(30) not null,
razonSocial varchar(40) not null,
rubro varchar(20) not null,
tipo char not null
);

create table NotaVenta(
id_venta int primary key,
fecha date not null,
monto float not null,
id_cliente int not null,
foreign key(id_cliente) references Cliente(id_cliente)
);

create table DetalleVenta(
id_venta int not null,
id_detalle int not null,
cantidad int not null,
id_producto int not null,
id_almacen int not null,
primary key(id_venta, id_detalle),
foreign key(id_venta) references NotaVenta(id_venta),
foreign key(id_producto,id_almacen) references ProductoAlm(id_producto,id_almacen)
);

-----ejemplo de clase
CREATE PROCEDURE descuento_venta
@id_v int
AS
BEGIN
declare @desc int
  select @desc=(select descuento from cliente as c, notaventa as v     
  where c.id_cliente = v.id_cliente and id_venta=@id_v)

  update notaventa set monto = monto - (@desc * monto)/100
  where id_venta=@id_v
END
alter table cliente add descuento int