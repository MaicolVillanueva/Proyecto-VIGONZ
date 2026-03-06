--COMANDO PARA CREAR UNA BASDE DE DATOS
CREATE DATABASE VIGONZ
GO

USE VIGONZ;
GO
--CREAR LA TABLA DE MATERIALES 
CREATE TABLE Materiales(
--CALVE PRIMARIA (FK): IDENTIFICADOR UNICO DE CADA MATERIAL - INT PARA NUMERO ENTERO
-- PRIMATE KEY (1,1)	HACE QUE SEA AUTOMATICAMANTE (1,2,3,......) 
ID_Material INT IDENTITY(1,1) PRIMARY KEY,
--NOMBRE DEL MATERIAL (EJ: CALSIO NEGRO, PLANTA BLANCA , PASADOR BLANCO,...)
Nombre NVARCHAR(100) NOT NULL,
--TIPO DE MATERIAL (EJ, CALSIO, PASADOR, PLANTA)
Tipo NVARCHAR(50) NULL,
--PARA LA MEDIDA (METRO CUADRADO, UNIDAD, KILO, LITRO, LATA,...)
UnidadMedida NVARCHAR(20) NOT NULL,
--COSTO DEL MATERIAL (CLASIO, PANTA,ETC, .....)
--DECIMAL (10,2)  PERMITE NUMEROS DE 10 DIGITOS TOTALES, 2 PARA DOS DIGITOS DESPUES DEL PUNTO
CostoUnitario DECIMAL(10,2) NOT NULL
);
GO
--TABLA PRODUCTO
CREATE TABLE Productos(
--CLAVE PRIMARIA (FK) 
ID_Producto INT IDENTITY (1,1) PRIMARY KEY,
--NOMBRE DEL MODELO CALSADO ("BOTIN CLASIO, URBANAS, VANS)
NombreModelo NVARCHAR (50) NOT NULL,
--CODIGO O REFERENCIA DEL PRODUCTO PARA EL INVENTARIO
ReferenciaSKU NVARCHAR (50) UNIQUE NOT NULL,
--ESTIDO DE CALASDO (CASUAL,DEPOSTIVAS , FORMAL)
Estilo NVARCHAR (50) NOT NULL,
--COLOR PRINCIPAL
Color NVARCHAR (50) NOT NULL,
--(PRECIO DE VENTA AL PUBLICO 
PrecioVenta DECIMAL (10,2) NOT NULL,
--FECHA  EN QUE EL PRODUCTO FUE LANZADO O REGISTRADO
FechaRegistro DATE DEFAULT GETDATE()
);


-- CREAR LA TABLA DE RELACIÓN ENTRE PRODUCTOS Y MATERIALES
CREATE TABLE ListasMateriales(
-- Clave Primaria compuesta (opcionalmente puedes usar un ID_Lista IDENTITY)
-- Aquí usamos las dos FKs como claves primarias y las definimos como FKs.

-- Clave Foránea 1: Apunta a la tabla Productos
ID_Producto INT NOT NULL,
-- Clave Foránea 2: Apunta a la tabla Materiales
ID_Material INT NOT NULL,
-- Cantidad necesaria de ese material para fabricar 1 unidad del producto.
-- Se recomienda DECIMAL por si necesitas 0.5 metros de cuero, por ejemplo.
CantidadNecesaria DECIMAL (10,4) NOT NULL,
-- Definición de la Clave Primaria COMPUESTA
CONSTRAINT PK_ListasMateriales PRIMARY KEY (ID_Producto, ID_Material),
-- Definición de las Claves Foráneas (Foreign Keys)
CONSTRAINT FK_Listas_Producto FOREIGN KEY (ID_Producto)
REFERENCES Productos (ID_Producto),

CONSTRAINT FK_Listas_Material FOREIGN KEY (ID_Material)
REFERENCES Materiales (ID_Material)
   );

--CREAR TABLA CLIENTE
CREATE TABLE Clientes (
--CLAVE PRIMARIA (FK) AUTOINCREMENTAL
ID_Cliente INT IDENTITY (1,1) PRIMARY KEY,
--NOMBRE COMPLETO DEL CLIENTE
Nombre NVARCHAR (150) NOT NULL,
--CALVE DE IDENTICACION FISCAL O DOCUMENTO (OCIONAL PERO UTIL)
RFC_DNI NVARCHAR (20) NULL,
--DIRECCION DE FACTURACION O ENVIO PRINCIPAL
Direccion NVARCHAR (255) NULL,
--CIUDAD
Ciudad NVARCHAR (100) NULL,
--CORREO ELECTROICO (IDEALMENTE UNICO Y OBLIGATORIO PARA EL CONTACTO)
Email NVARCHAR (100) UNIQUE NOT NULL,
--NUMERO DE TELEFONO
Telefono NVARCHAR (20) NULL
);
--CREA TABALA DE PEDIDOS GENERALES 
CREATE TABLE Pedidos(
 -- Clave Primaria (PK) autoincremental para identificar cada pedido único
ID_Pedido INT IDENTITY (1,1) PRIMARY KEY,
-- Clave Foránea (FK): Conexión con la tabla Clientes
-- Indica quién hizo el pedido. Debe ser un cliente válido.
ID_Cliente INT NOT NULL,
-- Fecha y hora en que se registró el pedido
FechaPedido DATETIME DEFAULT GETDATE () NOT NULL,
-- Fecha estimada o real de entrega del pedido
FechaEntregaPrevista DATE NULL,
-- Estado actual del pedido (Ej: 'Pendiente', 'En Producción', 'Enviado', 'Completado', 'Cancelado')
Estado NVARCHAR (50) NOT NULL,
-- Definición de la Clave Foránea
CONSTRAINT FK_Pedidos_Cliente FOREIGN KEY (ID_Cliente)
REFERENCES Clientes (ID_Cliente)
);
-- CREAR LA TABLA DETALLEPEDIDO (Los artículos específicos dentro de un pedido)
CREATE TABLE DetallePedido(
-- Clave Primaria que identifica cada línea de producto dentro de un pedido
ID_Detalle INT IDENTITY (1,1) PRIMARY KEY,
 -- Clave Foránea 1: Apunta a la tabla Pedidos (a qué orden pertenece)
ID_Pedido INT NOT NULL,
-- Clave Foránea 2: Apunta a la tabla Productos (qué zapato se pidió)
ID_Producto INT NOT NULL,
  -- Número de pares del producto solicitado
Cantidad INT NOT NULL,
 -- Precio unitario en el momento del pedido (importante para contabilidad)
PrecioUnitarioPalicado DECIMAL (10,2) NOT NULL,
-- Definición de las Claves Foráneas
CONSTRAINT FK_Detalle_Pedido FOREIGN KEY (ID_Pedido)
-- Restricción para asegurar que un cliente no pueda pedir 0 o menos productos
REFERENCES Pedidos (ID_Pedido),

CONSTRAINT FK_Detalle_Producto FOREIGN KEY (ID_Producto)
REFERENCES Productos (ID_Producto),
-- Restricción para asegurar que un cliente no pueda pedir 0 o menos productos
CONSTRAINT CHK_Cantidad_Positiva CHECK (Cantidad > 0)
);

-- CREAR LA TABLA DE ÓRDENES DE TRABAJO/PRODUCCIÓN
CREATE TABLE OrdenesTrabajo(
-- Clave Primaria (PK) autoincremental
ID_Orden INT IDENTITY (1,1) PRIMARY KEY,
-- Clave Foránea (FK): El producto que debe ser fabricado
ID_Producto INT NOT NULL,
-- La cantidad total de pares a producir en esta orden
CantidadProducir INT NOT NULL,
-- Opcional: El detalle del pedido que disparó esta orden (si aplica)
ID_DetallePedido INT NULL,
-- Fecha en que se inició la producción
FechaInicio DATE DEFAULT GETDATE () NOT NULL,
-- Fecha estimada o real de finalización
FechaFinalizacion DATE NULL,
-- Estado de la orden ('Pendiente', 'En Proceso', 'Terminada', 'Pausada')
EstadoProduccion NVARCHAR (50) NOT NULL,
-- Definición de las Claves Foráneas
CONSTRAINT FK_Orden_Producto FOREIGN KEY (ID_Producto)
REFERENCES Productos (ID_Producto),
-- Relación con el detalle del pedido (opcional si la orden viene de una venta)
CONSTRAINT FK_Orden_DetallePedido FOREIGN KEY (ID_DetallePedido)
REFERENCES Detallepedido (ID_Detalle)
);
-- CREAR LA TABLA DE FASES ESTÁNDAR DE PRODUCCIÓN
CREATE TABLE FaseProduccion(
ID_Fase INT IDENTITY (1,1) PRIMARY KEY,
NombreFase NVARCHAR NOT NULL,-- Ej: 'Corte de Material', 'Ensamblaje', 'Pegado de Suela', 'Acabado y Empaque'
Descripcion NVARCHAR NOT NULL,
);

--CREAR TABLA DE EMPLEADOS
CREATE TABLE Empleados(
--CLAVE PRIMARI (FK) AUTOINCREMENTAL
ID_Empleado INT IDENTITY (1,1) PRIMARY KEY,
--DATOS DEL PEROSNAL 
Nombre NVARCHAR (100) NOT NULL,
Apellido NVARCHAR (100) NOT NULL,
-- Rol o puesto (Ej: 'Supervisor de Corte', 'Operario de Ensamblaje', 'Almacenista')
Cargo NVARCHAR (100)  NULL,
-- Información de contacto (ej: Correo interno)
Email NVARCHAR (100) NULL UNIQUE,
-- Fecha de contratación
FechaContratacion DATE NOT NULL
);


-- CREAR LA TABLA DE REGISTRO DEL PROCESO DE FABRICACIÓN
CREATE TABLE RegistroFases(
-- Clave Primaria (PK) autoincremental
ID_Registro INT IDENTITY (1,1) PRIMARY KEY,
-- Clave Foránea 1: La orden de producción que se está registrando
ID_Orden INT NOT NULL,
-- Clave Foránea 2: La fase de producción que se completó
ID_Fase INT  NOT NULL,
-- Empleado o supervisor que completó la fase (FK, definida más abajo)
ID_Empleado INT NULL,
-- Marca de tiempo de cuándo comenzó la fase
TiempoInicio DATETIME NOT NULL,
-- Marca de tiempo de cuándo terminó la fase
TiempoFin DATETIME NULL,
-- Cantidad de piezas completadas en esta fase (útil para control de calidad)
CantidadCompletada INT NULL,
-- Definición de Claves Foráneas (la FK a Empleados se añade después)
CONSTRAINT FK_Registro_Orden FOREIGN KEY (ID_Orden)
REFERENCES OrdenesTrabajo (ID_Orden),

CONSTRAINT FK_Registro_Fase FOREIGN KEY (ID_Fase)
REFERENCES FaseProduccion (ID_Fase)
);

ALTER TABLE RegistroFases
ADD CONSTRAINT FK_Registro_Empleado FOREIGN KEY (ID_Empleado)
REFERENCES Empleados (ID_Empleado);

