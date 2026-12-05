-- Instalacion de la base
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS salon_eventos CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE salon_eventos;

SET NAMES utf8mb4;

-- Roles del sistema-
CREATE TABLE IF NOT EXISTS roles (
  id          INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del rol',
  nombre      VARCHAR(50)  NOT NULL COMMENT 'Nombre único del rol',
  descripcion VARCHAR(255) NOT NULL COMMENT 'Qué hace ese puesto en el sistema',
  PRIMARY KEY (id),
  UNIQUE KEY uq_roles_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Puestos del personal; definen a qué módulos se entra';

INSERT IGNORE INTO roles (id, nombre, descripcion) VALUES
  (1, 'Administrador',            'Control total del sistema: usuarios, catálogos, cajas y reportes'),
  (2, 'Cajero de snacks',         'Registra comandas y cobros de la barra de snacks'),
  (3, 'Cocina',                   'Ve la cola de comandas y las marca como listas'),
  (4, 'Encargado de salones',     'Renta de salones para fiestas, contratos y cuotas'),
  (5, 'Encargado de brincolines', 'Renta de brincolines, instalación y garantías'),
  (6, 'Limpieza',                 'Libera salones y brincolines después de limpiarlos'),
  (7, 'Cliente',                  'Solo consulta información');

-- Usuarios 
CREATE TABLE IF NOT EXISTS usuarios (
  id             INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del usuario',
  nombre         VARCHAR(100) NOT NULL COMMENT 'Nombre completo',
  usuario        VARCHAR(30)  NOT NULL COMMENT 'Nombre de usuario para iniciar sesión (único)',
  password       VARCHAR(255) NOT NULL COMMENT 'Hash bcrypt de la contraseña, nunca texto plano',
  rol_id         INT          NOT NULL DEFAULT 7 COMMENT 'Rol del usuario (FK roles)',
  activo         TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '1 = puede iniciar sesión',
  creado_en      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de alta',
  actualizado_en DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Último cambio',
  PRIMARY KEY (id),
  UNIQUE KEY uq_usuarios_usuario (usuario),
  KEY fk_usuarios_rol (rol_id),
  CONSTRAINT fk_usuarios_rol FOREIGN KEY (rol_id) REFERENCES roles (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Personal y clientes que entran al sistema';

-- Usuarios de prueba
--   admin      / Admin123   (Administrador)
--   los demás  / Demo1234
INSERT IGNORE INTO usuarios (nombre, usuario, password, rol_id) VALUES
  ('Administrador General', 'admin',      '$2b$10$I24y7E8aC4.xgPat5GsUWO98xrkWrWuJRsEioYn.v0sfYB8iqsUby', 1),
  ('Carla Cajera',          'cajero',     '$2b$10$E3qJ.fvkPbX4jevCVyBIje9i2YkEEe/yIaC65M3A7.1WXQ7T5ub5q', 2),
  ('Pedro Cocinero',        'cocina',     '$2b$10$E3qJ.fvkPbX4jevCVyBIje9i2YkEEe/yIaC65M3A7.1WXQ7T5ub5q', 3),
  ('Sofía Salones',         'salones',    '$2b$10$E3qJ.fvkPbX4jevCVyBIje9i2YkEEe/yIaC65M3A7.1WXQ7T5ub5q', 4),
  ('Bruno Brincolines',     'brincolines','$2b$10$E3qJ.fvkPbX4jevCVyBIje9i2YkEEe/yIaC65M3A7.1WXQ7T5ub5q', 5),
  ('Luis Limpieza',         'limpieza',   '$2b$10$E3qJ.fvkPbX4jevCVyBIje9i2YkEEe/yIaC65M3A7.1WXQ7T5ub5q', 6),
  ('Ana Cliente',           'cliente',    '$2b$10$E3qJ.fvkPbX4jevCVyBIje9i2YkEEe/yIaC65M3A7.1WXQ7T5ub5q', 7);


SET NAMES utf8mb4;

-- Permisos por puesto 
CREATE TABLE IF NOT EXISTS rol_modulos (
  rol_id INT         NOT NULL COMMENT 'Rol (FK roles)',
  modulo VARCHAR(30) NOT NULL COMMENT 'Clave del módulo (usuarios, catalogos, caja-snacks, ...)',
  PRIMARY KEY (rol_id, modulo),
  CONSTRAINT fk_rolmod_rol FOREIGN KEY (rol_id) REFERENCES roles (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Módulos a los que entra cada rol; el Administrador siempre entra a todos';

INSERT IGNORE INTO rol_modulos (rol_id, modulo) VALUES
  (1,'usuarios'),(1,'catalogos'),(1,'caja-snacks'),(1,'cocina'),(1,'salones'),
  (1,'brincolines'),(1,'limpieza'),(1,'cajas'),(1,'consultas'),
  (2,'caja-snacks'),(2,'cocina'),(2,'cajas'),
  (3,'cocina'),
  (4,'salones'),(4,'cajas'),
  (5,'brincolines'),(5,'cajas'),
  (6,'limpieza'),
  (7,'consultas');

-- Galería de imágenes

CREATE TABLE IF NOT EXISTS imagenes (
  id        INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la imagen',
  nombre    VARCHAR(80)  NOT NULL COMMENT 'Nombre descriptivo',
  archivo   VARCHAR(255) NOT NULL COMMENT 'Ruta pública del archivo (/img/... o /uploads/...)',
  subido_en DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de carga',
  PRIMARY KEY (id),
  UNIQUE KEY uq_imagenes_archivo (archivo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Imágenes de alimentos, estilos, salones y brincolines; varias filas pueden usar la misma';

INSERT IGNORE INTO imagenes (id, nombre, archivo) VALUES
  (1, 'Hamburguesa',  '/img/catalogo/hamburguesa.svg'),
  (2, 'Pizza',        '/img/catalogo/pizza.svg'),
  (3, 'Alitas',       '/img/catalogo/alitas.svg'),
  (4, 'Papas fritas', '/img/catalogo/papas.svg'),
  (5, 'Refresco',     '/img/catalogo/refresco.svg'),
  (6, 'Frappé',       '/img/catalogo/frappe.svg'),
  (7, 'Postre',       '/img/catalogo/postre.svg'),
  (8, 'Salón',        '/img/catalogo/salon.svg'),
  (9, 'Brincolín',    '/img/catalogo/brincolin.svg');

-- Temporadas 
CREATE TABLE IF NOT EXISTS temporadas (
  id           INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la temporada',
  nombre       VARCHAR(60) NOT NULL COMMENT 'Nombre (Día de Muertos, Navidad)',
  fecha_inicio DATE        NOT NULL COMMENT 'Primer día en que se vende',
  fecha_fin    DATE        NOT NULL COMMENT 'Último día en que se vende',
  activo       TINYINT(1)  NOT NULL DEFAULT 1 COMMENT '0 = temporada suspendida',
  PRIMARY KEY (id),
  UNIQUE KEY uq_temporadas_nombre (nombre),
  CONSTRAINT ck_temporadas_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Menús de temporada planeados con anticipación';

INSERT IGNORE INTO temporadas (id, nombre, fecha_inicio, fecha_fin) VALUES
  (1, 'Día de Muertos', '2026-10-25', '2026-11-03'),
  (2, 'Navidad',        '2026-12-01', '2027-01-06');

-- Categorías del menú
CREATE TABLE IF NOT EXISTS categorias (
  id             INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la categoría',
  nombre         VARCHAR(60) NOT NULL COMMENT 'Nombre (Hamburguesas, Pizzas, ...)',
  permite_quitar TINYINT(1)  NOT NULL DEFAULT 1 COMMENT '0 = no se pueden quitar ingredientes (pizza, alitas)',
  orden          INT         NOT NULL DEFAULT 0 COMMENT 'Orden en el menú',
  PRIMARY KEY (id),
  UNIQUE KEY uq_categorias_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Secciones del menú de la barra de snacks';

INSERT IGNORE INTO categorias (id, nombre, permite_quitar, orden) VALUES
  (1, 'Hamburguesas', 1, 1),
  (2, 'Pizzas',       0, 2),
  (3, 'Alitas',       0, 3),
  (4, 'Snacks',       1, 4),
  (5, 'Bebidas',      1, 5),
  (6, 'Postres',      1, 6);

-- Ingredientes 
CREATE TABLE IF NOT EXISTS ingredientes (
  id     INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del ingrediente',
  nombre VARCHAR(60) NOT NULL COMMENT 'Nombre único',
  activo TINYINT(1)  NOT NULL DEFAULT 1 COMMENT '0 = ya no se usa',
  PRIMARY KEY (id),
  UNIQUE KEY uq_ingredientes_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Ingredientes que pueden formar parte de una receta o venderse como extra';

INSERT IGNORE INTO ingredientes (id, nombre) VALUES
  (1,'Pan'),(2,'Carne de res'),(3,'Pollo BBQ'),(4,'Queso amarillo'),(5,'Lechuga'),
  (6,'Jitomate'),(7,'Cebolla'),(8,'Pepinillos'),(9,'Mayonesa'),(10,'Catsup'),
  (11,'Mostaza'),(12,'Tocino'),(13,'Jalapeños'),(14,'Aguacate'),(15,'Masa'),
  (16,'Salsa de tomate'),(17,'Queso mozzarella'),(18,'Pepperoni'),(19,'Champiñones'),(20,'Carne molida'),
  (21,'Alitas de pollo'),(22,'Aderezo ranch'),(23,'Apio y zanahoria'),(24,'Papas'),(25,'Queso cheddar'),
  (26,'Hielo'),(27,'Leche'),(28,'Base de frappé'),(29,'Crema batida'),(30,'Chispas de chocolate'),
  (31,'Jarabe de chocolate'),(32,'Pan de muerto'),(33,'Chocolate caliente'),(34,'Fruta de temporada'),(35,'Elote');

-- Productos / recetas 
CREATE TABLE IF NOT EXISTS productos (
  id                   INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del producto',
  categoria_id         INT NOT NULL COMMENT 'Sección del menú (FK categorias)',
  nombre               VARCHAR(80)  NOT NULL COMMENT 'Nombre en el menú',
  descripcion          VARCHAR(255) NULL COMMENT 'Descripción corta',
  precio_base          DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Precio sin extras; si tiene tamaños, manda el precio del tamaño',
  piezas_por_orden     INT NULL COMMENT 'Piezas que trae una orden (alitas = 10); NULL si no aplica',
  requiere_preparacion TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 = va a cocina; 0 = se entrega al momento (refresco)',
  imagen_id            INT NULL COMMENT 'Imagen del alimento (FK imagenes)',
  temporada_id         INT NULL COMMENT 'Si es de temporada, solo se vende entre sus fechas (FK temporadas)',
  vigente_hasta        DATETIME NULL COMMENT 'Vigencia de existencias; al pasar, el sistema lo desactiva solo',
  activo               TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 = se puede vender',
  motivo_inactivo      ENUM('manual','vigencia') NULL COMMENT 'Por qué se desactivó',
  creado_en            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de alta',
  actualizado_en       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Último cambio',
  PRIMARY KEY (id),
  UNIQUE KEY uq_productos_nombre (nombre),
  KEY idx_productos_categoria (categoria_id),
  CONSTRAINT fk_productos_categoria FOREIGN KEY (categoria_id) REFERENCES categorias (id),
  CONSTRAINT fk_productos_imagen    FOREIGN KEY (imagen_id)    REFERENCES imagenes (id) ON DELETE SET NULL,
  CONSTRAINT fk_productos_temporada FOREIGN KEY (temporada_id) REFERENCES temporadas (id) ON DELETE SET NULL,
  CONSTRAINT ck_productos_precio CHECK (precio_base >= 0),
  CONSTRAINT ck_productos_piezas CHECK (piezas_por_orden IS NULL OR piezas_por_orden > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Recetas del menú; no existen combos ni descuentos (US-10)';

INSERT IGNORE INTO productos (id, categoria_id, nombre, descripcion, precio_base, piezas_por_orden, requiere_preparacion, imagen_id, temporada_id, vigente_hasta, activo) VALUES
  (1, 1, 'Hamburguesa clásica',      'Carne de res a la parrilla con todo',            85, NULL, 1, 1, NULL, NULL, 1),
  (2, 1, 'Hamburguesa de pollo BBQ', 'Pollo bañado en salsa BBQ',                      95, NULL, 1, 1, NULL, NULL, 1),
  (3, 2, 'Pizza',                    'Elige estilo y tamaño',                           0, NULL, 1, 2, NULL, NULL, 1),
  (4, 3, 'Alitas',                   'Orden de alitas con el estilo que elijas',      120,   10, 1, 3, NULL, NULL, 1),
  (5, 4, 'Papas fritas',             'Papas a la francesa',                            45, NULL, 1, 4, NULL, NULL, 1),
  (6, 5, 'Refresco',                 'Refresco frío; se entrega al momento',            0, NULL, 0, 5, NULL, NULL, 1),
  (7, 5, 'Frappé',                   'Frappé con el sabor que elijas',                  0, NULL, 1, 6, NULL, NULL, 1),
  (8, 6, 'Pan de muerto con chocolate', 'Solo en temporada de Día de Muertos',          60, NULL, 1, 7, 1,    NULL, 1),
  (9, 5, 'Ponche navideño',          'Ponche caliente de frutas, solo en Navidad',      40, NULL, 1, 7, 2,    NULL, 1),
  (10, 4, 'Elote en vaso',           'Producto con existencias limitadas (vigencia vencida)', 40, NULL, 1, 4, NULL, '2026-10-18 22:00:00', 1);

-- Ingredientes de cada receta
CREATE TABLE IF NOT EXISTS producto_ingredientes (
  producto_id    INT NOT NULL COMMENT 'Producto (FK productos)',
  ingrediente_id INT NOT NULL COMMENT 'Ingrediente (FK ingredientes)',
  tipo           ENUM('fijo','movil') NOT NULL COMMENT 'fijo = base del platillo; movil = el cliente lo puede quitar',
  PRIMARY KEY (producto_id, ingrediente_id),
  CONSTRAINT fk_prodingr_producto    FOREIGN KEY (producto_id)    REFERENCES productos (id) ON DELETE CASCADE,
  CONSTRAINT fk_prodingr_ingrediente FOREIGN KEY (ingrediente_id) REFERENCES ingredientes (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Receta: qué ingredientes lleva cada producto y si son fijos o móviles';

INSERT IGNORE INTO producto_ingredientes (producto_id, ingrediente_id, tipo) VALUES
  (1,1,'fijo'),(1,2,'fijo'),(1,4,'movil'),(1,5,'movil'),(1,6,'movil'),(1,7,'movil'),(1,8,'movil'),(1,9,'movil'),(1,10,'movil'),(1,11,'movil'),
  (2,1,'fijo'),(2,3,'fijo'),(2,5,'movil'),(2,6,'movil'),(2,7,'movil'),(2,8,'movil'),(2,9,'movil'),
  (3,15,'fijo'),(3,16,'fijo'),(3,17,'fijo'),
  (4,21,'fijo'),
  (5,24,'fijo'),
  (6,26,'movil'),
  (7,27,'fijo'),(7,28,'fijo'),(7,26,'fijo'),(7,29,'movil'),(7,31,'movil'),
  (8,32,'fijo'),(8,33,'fijo'),
  (9,34,'fijo'),
  (10,35,'fijo'),(10,9,'movil'),(10,4,'movil');

-- Extras con costo 
CREATE TABLE IF NOT EXISTS producto_extras (
  producto_id    INT NOT NULL COMMENT 'Producto (FK productos)',
  ingrediente_id INT NOT NULL COMMENT 'Ingrediente que se agrega (FK ingredientes)',
  precio         DECIMAL(10,2) NOT NULL COMMENT 'Costo adicional del extra (mayor que 0)',
  PRIMARY KEY (producto_id, ingrediente_id),
  CONSTRAINT fk_prodext_producto    FOREIGN KEY (producto_id)    REFERENCES productos (id) ON DELETE CASCADE,
  CONSTRAINT fk_prodext_ingrediente FOREIGN KEY (ingrediente_id) REFERENCES ingredientes (id),
  CONSTRAINT ck_prodext_precio CHECK (precio > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Ingredientes extra que se cobran aparte en cada producto';

INSERT IGNORE INTO producto_extras (producto_id, ingrediente_id, precio) VALUES
  (1,2,30),(1,4,10),(1,12,15),(1,13,8),(1,14,15),
  (2,4,10),(2,12,15),
  (3,18,20),(3,19,15),(3,17,15),
  (4,22,12),(4,23,10),
  (5,25,12),(5,12,15),
  (7,29,10),(7,30,8);

-- Estilos / sabores 
CREATE TABLE IF NOT EXISTS estilos (
  id           INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del estilo',
  producto_id  INT NOT NULL COMMENT 'Producto al que pertenece (FK productos)',
  nombre       VARCHAR(60)  NOT NULL COMMENT 'Nombre del estilo o sabor',
  descripcion  VARCHAR(255) NULL COMMENT 'Ingredientes del estilo (italiana: champiñones, pepperoni, carne molida)',
  precio_extra DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Diferencia de precio de este estilo',
  imagen_id    INT NULL COMMENT 'Imagen del estilo; puede ser la misma del producto (FK imagenes)',
  temporada_id INT NULL COMMENT 'Sabor de temporada (FK temporadas)',
  activo       TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 = disponible',
  PRIMARY KEY (id),
  UNIQUE KEY uq_estilos_producto_nombre (producto_id, nombre),
  CONSTRAINT fk_estilos_producto  FOREIGN KEY (producto_id)  REFERENCES productos (id) ON DELETE CASCADE,
  CONSTRAINT fk_estilos_imagen    FOREIGN KEY (imagen_id)    REFERENCES imagenes (id) ON DELETE SET NULL,
  CONSTRAINT fk_estilos_temporada FOREIGN KEY (temporada_id) REFERENCES temporadas (id) ON DELETE SET NULL,
  CONSTRAINT ck_estilos_precio CHECK (precio_extra >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Estilos de pizza, sabores de alitas, refresco y frappé';

INSERT IGNORE INTO estilos (producto_id, nombre, descripcion, precio_extra, imagen_id, temporada_id) VALUES
  (3,'Italiana','Champiñones, pepperoni y carne molida',0,2,NULL),
  (3,'Mexicana','Chorizo, jalapeño, cebolla y frijol',0,2,NULL),
  (3,'Hawaiana','Jamón y piña',0,2,NULL),
  (3,'Pepperoni','Doble pepperoni',0,2,NULL),
  (3,'Carnes frías','Jamón, salami, salchicha y pepperoni',15,2,NULL),
  (3,'Combinada','Mitad y mitad de dos estilos',15,2,NULL),
  (4,'BBQ',NULL,0,3,NULL),(4,'Habanero',NULL,0,3,NULL),(4,'Chipotle',NULL,0,3,NULL),
  (6,'Coca-Cola',NULL,0,5,NULL),(6,'Pepsi',NULL,0,5,NULL),(6,'Manzanita',NULL,0,5,NULL),(6,'Fanta',NULL,0,5,NULL),
  (7,'Chocolate con chispitas',NULL,0,6,NULL),
  (7,'Fresa con crema batida',NULL,0,6,NULL),
  (7,'Calabaza especiada','Sabor de temporada',10,6,1);

-- Tamaños con su precio
CREATE TABLE IF NOT EXISTS tamanos (
  id          INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del tamaño',
  producto_id INT NOT NULL COMMENT 'Producto (FK productos)',
  nombre      VARCHAR(40) NOT NULL COMMENT 'Chica, mediana, familiar...',
  precio      DECIMAL(10,2) NOT NULL COMMENT 'Precio del producto en este tamaño',
  orden       INT NOT NULL DEFAULT 0 COMMENT 'Orden de menor a mayor',
  PRIMARY KEY (id),
  UNIQUE KEY uq_tamanos_producto_nombre (producto_id, nombre),
  CONSTRAINT fk_tamanos_producto FOREIGN KEY (producto_id) REFERENCES productos (id) ON DELETE CASCADE,
  CONSTRAINT ck_tamanos_precio CHECK (precio > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Tamaños de un producto; si existen, sustituyen al precio base';

INSERT IGNORE INTO tamanos (producto_id, nombre, precio, orden) VALUES
  (3,'Chica',120,1),(3,'Mediana',165,2),(3,'Familiar',230,3),
  (6,'Vaso 500 ml',25,1),(6,'Botella 2 L',45,2),
  (7,'Mediano',55,1),(7,'Grande',65,2);

-- Mesas 
CREATE TABLE IF NOT EXISTS mesas (
  id        INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la mesa',
  numero    INT NOT NULL COMMENT 'Número visible de la mesa (1 a 500)',
  capacidad INT NOT NULL DEFAULT 4 COMMENT 'Personas que caben',
  activo    TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 = aparece en caja',
  PRIMARY KEY (id),
  UNIQUE KEY uq_mesas_numero (numero),
  CONSTRAINT ck_mesas_numero CHECK (numero BETWEEN 1 AND 500),
  CONSTRAINT ck_mesas_capacidad CHECK (capacidad BETWEEN 1 AND 30)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Mesas de la barra de snacks; arranca con 15';

INSERT IGNORE INTO mesas (numero) VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15);

-- Salones y su mobiliario 
CREATE TABLE IF NOT EXISTS mobiliario (
  id     INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del tipo de mobiliario',
  nombre VARCHAR(60) NOT NULL COMMENT 'Sillas, mesas, manteles blancos, bocina',
  PRIMARY KEY (id),
  UNIQUE KEY uq_mobiliario_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Tipos de mobiliario que puede tener un salón';

INSERT IGNORE INTO mobiliario (id, nombre) VALUES
  (1,'Sillas'),(2,'Mesas'),(3,'Manteles blancos'),(4,'Bocina (sin música)');

CREATE TABLE IF NOT EXISTS salones (
  id              INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del salón',
  nombre          VARCHAR(80) NOT NULL COMMENT 'Nombre del salón',
  tamano          ENUM('chico','mediano','grande') NOT NULL COMMENT 'Tamaño del salón',
  aforo_maximo    INT NOT NULL COMMENT 'Máximo de personas permitidas',
  max_brincolines INT NOT NULL DEFAULT 1 COMMENT 'Brincolines incluidos: 1 chico/mediano, 2 grande',
  precio_renta    DECIMAL(10,2) NOT NULL COMMENT 'Precio de renta por evento',
  cuota_garantia  DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Cuota que se devuelve si se entrega limpio',
  descripcion     VARCHAR(255) NULL COMMENT 'Descripción corta',
  imagen_id       INT NULL COMMENT 'Foto del salón (FK imagenes)',
  activo          TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1 = se puede rentar',
  PRIMARY KEY (id),
  UNIQUE KEY uq_salones_nombre (nombre),
  CONSTRAINT fk_salones_imagen FOREIGN KEY (imagen_id) REFERENCES imagenes (id) ON DELETE SET NULL,
  CONSTRAINT ck_salones_aforo CHECK (aforo_maximo > 0),
  CONSTRAINT ck_salones_brincolines CHECK (max_brincolines BETWEEN 0 AND 2),
  CONSTRAINT ck_salones_precio CHECK (precio_renta >= 0 AND cuota_garantia >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Salones para fiestas';

INSERT IGNORE INTO salones (id, nombre, tamano, aforo_maximo, max_brincolines, precio_renta, cuota_garantia, descripcion, imagen_id) VALUES
  (1,'Salón Burbuja', 'chico',   40, 1, 3500, 1000, 'Ideal para fiestas infantiles pequeñas', 8),
  (2,'Salón Arcoíris','mediano', 80, 1, 5500, 1500, 'Con área de juegos techada', 8),
  (3,'Salón Cielo',   'grande', 150, 2, 8500, 2500, 'El más amplio, con jardín', 8);

CREATE TABLE IF NOT EXISTS salon_mobiliario (
  salon_id      INT NOT NULL COMMENT 'Salón (FK salones)',
  mobiliario_id INT NOT NULL COMMENT 'Tipo de mobiliario (FK mobiliario)',
  cantidad      INT NOT NULL COMMENT 'Piezas disponibles en ese salón',
  PRIMARY KEY (salon_id, mobiliario_id),
  CONSTRAINT fk_salmob_salon      FOREIGN KEY (salon_id)      REFERENCES salones (id) ON DELETE CASCADE,
  CONSTRAINT fk_salmob_mobiliario FOREIGN KEY (mobiliario_id) REFERENCES mobiliario (id),
  CONSTRAINT ck_salmob_cantidad CHECK (cantidad >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Mobiliario con el que cuenta cada salón';

INSERT IGNORE INTO salon_mobiliario (salon_id, mobiliario_id, cantidad) VALUES
  (1,1,40),(1,2,5),(1,3,5),(1,4,1),
  (2,1,80),(2,2,10),(2,3,10),(2,4,1),
  (3,1,150),(3,2,19),(3,3,19),(3,4,1);

-- Brincolines
CREATE TABLE IF NOT EXISTS brincolines (
  id          INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador del brincolín',
  nombre      VARCHAR(80) NOT NULL COMMENT 'Nombre o modelo',
  descripcion VARCHAR(255) NULL COMMENT 'Descripción corta',
  largo_m     DECIMAL(5,2) NOT NULL COMMENT 'Largo en metros',
  ancho_m     DECIMAL(5,2) NOT NULL COMMENT 'Ancho en metros',
  alto_m      DECIMAL(5,2) NOT NULL COMMENT 'Alto en metros',
  precio_dia  DECIMAL(10,2) NOT NULL COMMENT 'Precio de renta por día completo',
  garantia    DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Garantía que deja el cliente',
  estado      ENUM('disponible','en_limpieza','en_reparacion','baja') NOT NULL DEFAULT 'disponible' COMMENT 'Estado físico del equipo',
  imagen_id   INT NULL COMMENT 'Foto del brincolín (FK imagenes)',
  PRIMARY KEY (id),
  UNIQUE KEY uq_brincolines_nombre (nombre),
  CONSTRAINT fk_brincolines_imagen FOREIGN KEY (imagen_id) REFERENCES imagenes (id) ON DELETE SET NULL,
  CONSTRAINT ck_brincolines_medidas CHECK (largo_m > 0 AND ancho_m > 0 AND alto_m > 0),
  CONSTRAINT ck_brincolines_precio CHECK (precio_dia > 0 AND garantia >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Catálogo de brincolines para renta';

INSERT IGNORE INTO brincolines (id, nombre, descripcion, largo_m, ancho_m, alto_m, precio_dia, garantia, estado, imagen_id) VALUES
  (1,'Castillo Arcoíris','Castillo con resbaladilla',        4.00, 4.00, 3.50, 1500, 1000, 'disponible', 9),
  (2,'Tobogán Tropical', 'Tobogán doble de 4 m de alto',     6.00, 3.00, 4.00, 1800, 1200, 'disponible', 9),
  (3,'Mini Burbuja',     'Para niños de 2 a 5 años',          3.00, 3.00, 2.50,  800,  600, 'disponible', 9),
  (4,'Dino Park',        'Con figuras de dinosaurios',        5.00, 4.00, 3.50, 1200,  800, 'en_limpieza', 9);


SET NAMES utf8mb4;

-- imagenes

UPDATE imagenes SET archivo = '/img/catalogo/hamburguesa.jpg' WHERE archivo = '/img/catalogo/hamburguesa.svg';
UPDATE imagenes SET archivo = '/img/catalogo/pizza.jpg'       WHERE archivo = '/img/catalogo/pizza.svg';
UPDATE imagenes SET archivo = '/img/catalogo/alitas.jpg'      WHERE archivo = '/img/catalogo/alitas.svg';
UPDATE imagenes SET archivo = '/img/catalogo/papas.jpg'       WHERE archivo = '/img/catalogo/papas.svg';
UPDATE imagenes SET archivo = '/img/catalogo/refresco.jpg'    WHERE archivo = '/img/catalogo/refresco.svg';
UPDATE imagenes SET archivo = '/img/catalogo/frappe.jpg'      WHERE archivo = '/img/catalogo/frappe.svg';
UPDATE imagenes SET archivo = '/img/catalogo/postre.jpg'      WHERE archivo = '/img/catalogo/postre.svg';
UPDATE imagenes SET archivo = '/img/catalogo/brincolin.jpg'   WHERE archivo = '/img/catalogo/brincolin.svg';


SET NAMES utf8mb4;

-- Cajas 
CREATE TABLE IF NOT EXISTS cajas (
  id       INT NOT NULL AUTO_INCREMENT COMMENT 'Número de caja que sale en el ticket',
  nombre   VARCHAR(60) NOT NULL COMMENT 'Nombre visible de la caja',
  servicio ENUM('snacks','salones','brincolines') NOT NULL COMMENT 'Servicio que cobra esta caja',
  activo   TINYINT(1) NOT NULL DEFAULT 1 COMMENT '0 = caja fuera de servicio',
  PRIMARY KEY (id),
  UNIQUE KEY uq_cajas_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Cajas independientes por servicio (US-66)';

INSERT IGNORE INTO cajas (id, nombre, servicio) VALUES
  (1, 'Caja 1 — Barra de snacks', 'snacks'),
  (2, 'Caja 2 — Renta de salones', 'salones'),
  (3, 'Caja 3 — Renta de brincolines', 'brincolines');

-- Cuenta de una mesa
CREATE TABLE IF NOT EXISTS cuentas (
  id             INT NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la cuenta',
  mesa_id        INT NULL COMMENT 'Mesa (FK mesas); NULL si es para llevar',
  para_llevar    TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = se empaqueta, no ocupa mesa',
  cliente_nombre VARCHAR(80) NOT NULL COMMENT 'Nombre que se pide en caja (por si cambia de mesa)',
  estado         ENUM('abierta','cerrada') NOT NULL DEFAULT 'abierta' COMMENT 'Cerrada = la mesa se liberó',
  abierta_en     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Primera comanda',
  cerrada_en     DATETIME NULL COMMENT 'Cuándo se liberó la mesa',
  PRIMARY KEY (id),
  KEY ix_cuentas_mesa_estado (mesa_id, estado),
  CONSTRAINT fk_cuentas_mesa FOREIGN KEY (mesa_id) REFERENCES mesas (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Cuenta de una mesa o de un pedido para llevar (US-21, US-27)';

-- Comanda
CREATE TABLE IF NOT EXISTS comandas (
  id             INT NOT NULL AUTO_INCREMENT,
  folio          INT NOT NULL COMMENT 'Número de comanda',
  cuenta_id      INT NOT NULL COMMENT 'Cuenta de la mesa o del pedido para llevar (FK cuentas)',
  caja_id        INT NOT NULL COMMENT 'Caja donde se cobró (FK cajas)',
  usuario_id     INT NOT NULL COMMENT 'Quién atendió (FK usuarios)',
  mesa_id        INT NULL COMMENT 'Mesa (FK mesas); NULL si es para llevar',
  para_llevar    TINYINT(1) NOT NULL DEFAULT 0,
  cliente_nombre VARCHAR(80) NOT NULL,
  total          DECIMAL(10,2) NOT NULL COMMENT 'Suma de los artículos con extras',
  medio_pago     ENUM('efectivo','tarjeta','transferencia') NOT NULL COMMENT 'US-31',
  recibido       DECIMAL(10,2) NOT NULL COMMENT 'Lo que entregó el cliente',
  cambio         DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Solo en efectivo',
  referencia     VARCHAR(60) NULL COMMENT 'Autorización de tarjeta o folio de transferencia',
  estado         ENUM('pagada','cancelada') NOT NULL DEFAULT 'pagada' COMMENT 'Se paga al ordenar',
  creada_en      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_comandas_folio (folio),
  KEY ix_comandas_fecha (creada_en),
  CONSTRAINT fk_comandas_cuenta  FOREIGN KEY (cuenta_id)  REFERENCES cuentas (id),
  CONSTRAINT fk_comandas_caja    FOREIGN KEY (caja_id)    REFERENCES cajas (id),
  CONSTRAINT fk_comandas_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id),
  CONSTRAINT fk_comandas_mesa    FOREIGN KEY (mesa_id)    REFERENCES mesas (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Pedido hecho y pagado en caja, para mesa o para llevar (US-21, US-31)';

-- pedidp
CREATE TABLE IF NOT EXISTS comanda_articulos (
  id              INT NOT NULL AUTO_INCREMENT,
  comanda_id      INT NOT NULL COMMENT 'FK comandas',
  producto_id     INT NOT NULL COMMENT 'FK productos',
  estilo_id       INT NULL COMMENT 'FK estilos',
  tamano_id       INT NULL COMMENT 'FK tamanos',
  descripcion     VARCHAR(160) NOT NULL COMMENT 'Nombre como se vendió (Pizza Familiar · Hawaiana)',
  piezas          INT NULL COMMENT 'Piezas por orden al momento de vender (alitas = 10)',
  precio_unitario DECIMAL(10,2) NOT NULL COMMENT 'Precio ya con estilo y extras',
  va_a_cocina     TINYINT(1) NOT NULL COMMENT 'Copia de requiere_preparacion al vender',
  estado          ENUM('pendiente','en_preparacion','lista','entregada','cancelada') NOT NULL DEFAULT 'pendiente'
                  COMMENT 'US-29: entregada al momento si no se prepara; pendiente si va a cocina',
  lista_en        DATETIME NULL COMMENT 'Cocina la marcó lista (Sprint 6)',
  entregado_en    DATETIME NULL,
  PRIMARY KEY (id),
  KEY ix_articulos_estado (estado),
  CONSTRAINT fk_art_comanda  FOREIGN KEY (comanda_id)  REFERENCES comandas (id) ON DELETE CASCADE,
  CONSTRAINT fk_art_producto FOREIGN KEY (producto_id) REFERENCES productos (id),
  CONSTRAINT fk_art_estilo   FOREIGN KEY (estilo_id)   REFERENCES estilos (id),
  CONSTRAINT fk_art_tamano   FOREIGN KEY (tamano_id)   REFERENCES tamanos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Cada unidad pedida con su estado (US-23, US-29)';

CREATE TABLE IF NOT EXISTS articulo_modificaciones (
  id             INT NOT NULL AUTO_INCREMENT,
  articulo_id    INT NOT NULL COMMENT 'FK comanda_articulos',
  ingrediente_id INT NOT NULL COMMENT 'FK ingredientes',
  tipo           ENUM('quitar','extra') NOT NULL,
  nombre         VARCHAR(80) NOT NULL COMMENT 'Nombre del ingrediente al vender',
  precio         DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT '0 al quitar; costo del extra',
  PRIMARY KEY (id),
  CONSTRAINT fk_mod_articulo    FOREIGN KEY (articulo_id)    REFERENCES comanda_articulos (id) ON DELETE CASCADE,
  CONSTRAINT fk_mod_ingrediente FOREIGN KEY (ingrediente_id) REFERENCES ingredientes (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Ingredientes quitados (sin costo) y extras cobrados de cada unidad';

-- Ticket de cada cobro 
CREATE TABLE IF NOT EXISTS tickets (
  id          INT NOT NULL AUTO_INCREMENT,
  comanda_id  INT NOT NULL COMMENT 'FK comandas',
  folio       INT NOT NULL COMMENT 'Número de ticket',
  archivo_pdf VARCHAR(255) NULL COMMENT 'Se llena cuando se genera el PDF',
  emitido_en  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_tickets_folio (folio),
  UNIQUE KEY uq_tickets_comanda (comanda_id),
  CONSTRAINT fk_tickets_comanda FOREIGN KEY (comanda_id) REFERENCES comandas (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Ticket de cada cobro (US-28)';

-- Cancelación 
CREATE TABLE IF NOT EXISTS cancelaciones (
  id           INT NOT NULL AUTO_INCREMENT,
  comanda_id   INT NOT NULL COMMENT 'FK comandas',
  articulo_id  INT NULL COMMENT 'NULL = toda la comanda',
  motivo       VARCHAR(255) NOT NULL,
  monto        DECIMAL(10,2) NOT NULL COMMENT 'Lo que se cancela; NO se reembolsa',
  estado       ENUM('solicitada','aprobada','rechazada') NOT NULL DEFAULT 'solicitada',
  solicito_id  INT NOT NULL COMMENT 'Quién la pidió (FK usuarios)',
  autorizo_id  INT NULL COMMENT 'Administrador que la aprobó o rechazó (FK usuarios)',
  solicitada_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  resuelta_en  DATETIME NULL,
  PRIMARY KEY (id),
  KEY ix_cancelaciones_estado (estado),
  CONSTRAINT fk_canc_comanda  FOREIGN KEY (comanda_id)  REFERENCES comandas (id),
  CONSTRAINT fk_canc_articulo FOREIGN KEY (articulo_id) REFERENCES comanda_articulos (id),
  CONSTRAINT fk_canc_solicito FOREIGN KEY (solicito_id) REFERENCES usuarios (id),
  CONSTRAINT fk_canc_autorizo FOREIGN KEY (autorizo_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Cancelación sin reembolso aprobada por administración (US-30)';


SET NAMES utf8mb4;
-- cambios
SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comanda_articulos' AND COLUMN_NAME = 'preparacion_en');
SET @sql = IF(@existe = 0, "ALTER TABLE comanda_articulos ADD COLUMN preparacion_en DATETIME NULL COMMENT 'Cocina empezó a prepararlo' AFTER estado", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comanda_articulos' AND COLUMN_NAME = 'lista_por');
SET @sql = IF(@existe = 0, "ALTER TABLE comanda_articulos ADD COLUMN lista_por INT NULL COMMENT 'Quién de cocina lo marcó listo (FK usuarios)' AFTER lista_en", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comanda_articulos' AND COLUMN_NAME = 'entregado_por');
SET @sql = IF(@existe = 0, "ALTER TABLE comanda_articulos ADD COLUMN entregado_por INT NULL COMMENT 'Quién de recepción lo entregó (FK usuarios)' AFTER entregado_en", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @fk1 = (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
             WHERE TABLE_SCHEMA = DATABASE() AND CONSTRAINT_NAME = 'fk_art_lista_por');
SET @sql = IF(@fk1 = 0, 'ALTER TABLE comanda_articulos ADD CONSTRAINT fk_art_lista_por FOREIGN KEY (lista_por) REFERENCES usuarios (id) ON DELETE SET NULL', 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @fk2 = (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
             WHERE TABLE_SCHEMA = DATABASE() AND CONSTRAINT_NAME = 'fk_art_entregado_por');
SET @sql = IF(@fk2 = 0, 'ALTER TABLE comanda_articulos ADD CONSTRAINT fk_art_entregado_por FOREIGN KEY (entregado_por) REFERENCES usuarios (id) ON DELETE SET NULL', 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

-- avisos de cocina a recepción
CREATE TABLE IF NOT EXISTS avisos_recepcion (
  id         INT NOT NULL AUTO_INCREMENT,
  comanda_id INT NOT NULL COMMENT 'FK comandas',
  folio      INT NOT NULL COMMENT 'Número de comanda (para mostrarlo rápido)',
  destino    VARCHAR(40) NOT NULL COMMENT 'Mesa 5 o PARA LLEVAR',
  contenido  VARCHAR(500) NOT NULL COMMENT 'Lo que se liberó: 2 x Hamburguesa, 1 x Pizza...',
  parcial    TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = todavía quedan artículos en cocina (US-37)',
  creado_por INT NULL COMMENT 'Quién de cocina lo liberó (FK usuarios)',
  creado_en  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  visto_en   DATETIME NULL COMMENT 'Recepción lo cerró; NULL = sigue pendiente',
  visto_por  INT NULL COMMENT 'FK usuarios',
  PRIMARY KEY (id),
  KEY ix_avisos_pendientes (visto_en, creado_en),
  CONSTRAINT fk_aviso_comanda    FOREIGN KEY (comanda_id) REFERENCES comandas (id) ON DELETE CASCADE,
  CONSTRAINT fk_aviso_creado_por FOREIGN KEY (creado_por) REFERENCES usuarios (id) ON DELETE SET NULL,
  CONSTRAINT fk_aviso_visto_por  FOREIGN KEY (visto_por)  REFERENCES usuarios (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Avisos de cocina a recepción con número de comanda y contenido (US-35)';


SET NAMES utf8mb4;
-- INVENTARIO
SET @inv_nuevo = (SELECT COUNT(*) = 0 FROM information_schema.COLUMNS
                   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ingredientes' AND COLUMN_NAME = 'stock');

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ingredientes' AND COLUMN_NAME = 'unidad');
SET @sql = IF(@existe = 0, "ALTER TABLE ingredientes ADD COLUMN unidad ENUM('pieza','g','ml') NOT NULL DEFAULT 'pieza' COMMENT 'Unidad en que se cuenta' AFTER nombre", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ingredientes' AND COLUMN_NAME = 'stock');
SET @sql = IF(@existe = 0, "ALTER TABLE ingredientes ADD COLUMN stock DECIMAL(12,2) NULL COMMENT 'Existencia actual; NULL = no se controla (hielo, sal)' AFTER unidad", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ingredientes' AND COLUMN_NAME = 'stock_minimo');
SET @sql = IF(@existe = 0, "ALTER TABLE ingredientes ADD COLUMN stock_minimo DECIMAL(12,2) NOT NULL DEFAULT 0 COMMENT 'Debajo de esto se avisa que hay que surtir' AFTER stock", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'producto_ingredientes' AND COLUMN_NAME = 'cantidad');
SET @sql = IF(@existe = 0, "ALTER TABLE producto_ingredientes ADD COLUMN cantidad DECIMAL(10,2) NOT NULL DEFAULT 1 COMMENT 'Cuánto lleva una unidad del producto (en la unidad del ingrediente)'", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'producto_extras' AND COLUMN_NAME = 'cantidad');
SET @sql = IF(@existe = 0, "ALTER TABLE producto_extras ADD COLUMN cantidad DECIMAL(10,2) NOT NULL DEFAULT 1 COMMENT 'Cuánto se agrega al pedir el extra'", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'tamanos' AND COLUMN_NAME = 'factor_receta');
SET @sql = IF(@existe = 0, "ALTER TABLE tamanos ADD COLUMN factor_receta DECIMAL(5,2) NOT NULL DEFAULT 1 COMMENT 'Multiplica la receta: pizza mediana 1.5, familiar 2' AFTER precio", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;


-- Bitácora
CREATE TABLE IF NOT EXISTS movimientos_inventario (
  id             INT NOT NULL AUTO_INCREMENT,
  ingrediente_id INT NOT NULL COMMENT 'FK ingredientes',
  tipo           ENUM('entrada','venta','devolucion','ajuste','merma') NOT NULL,
  cantidad       DECIMAL(12,2) NOT NULL COMMENT 'Positiva entra, negativa sale',
  stock_despues  DECIMAL(12,2) NOT NULL COMMENT 'Cómo quedó el stock',
  comanda_id     INT NULL COMMENT 'Venta o devolución: de qué comanda',
  articulo_id    INT NULL COMMENT 'Venta o devolución: de qué unidad',
  usuario_id     INT NULL COMMENT 'Quién lo registró',
  nota           VARCHAR(160) NULL COMMENT 'Proveedor, factura o motivo',
  creado_en      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_movinv_ingrediente (ingrediente_id, creado_en),
  KEY ix_movinv_articulo (articulo_id),
  CONSTRAINT fk_movinv_ingrediente FOREIGN KEY (ingrediente_id) REFERENCES ingredientes (id),
  CONSTRAINT fk_movinv_comanda     FOREIGN KEY (comanda_id)     REFERENCES comandas (id) ON DELETE CASCADE,
  CONSTRAINT fk_movinv_articulo    FOREIGN KEY (articulo_id)    REFERENCES comanda_articulos (id) ON DELETE CASCADE,
  CONSTRAINT fk_movinv_usuario     FOREIGN KEY (usuario_id)     REFERENCES usuarios (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Movimientos de inventario de ingredientes (Sprint 7)';

-- Datos de ejemplo
UPDATE ingredientes SET
  unidad = CASE nombre
    WHEN 'Aderezo ranch' THEN 'ml'
    WHEN 'Aguacate' THEN 'g'
    WHEN 'Alitas de pollo' THEN 'pieza'
    WHEN 'Apio y zanahoria' THEN 'g'
    WHEN 'Base de frappé' THEN 'ml'
    WHEN 'Carne de res' THEN 'g'
    WHEN 'Carne molida' THEN 'g'
    WHEN 'Catsup' THEN 'ml'
    WHEN 'Cebolla' THEN 'g'
    WHEN 'Champiñones' THEN 'g'
    WHEN 'Chispas de chocolate' THEN 'g'
    WHEN 'Chocolate caliente' THEN 'ml'
    WHEN 'Crema batida' THEN 'ml'
    WHEN 'Elote' THEN 'g'
    WHEN 'Fruta de temporada' THEN 'g'
    WHEN 'Hielo' THEN 'g'
    WHEN 'Jalapeños' THEN 'g'
    WHEN 'Jarabe de chocolate' THEN 'ml'
    WHEN 'Jitomate' THEN 'g'
    WHEN 'Leche' THEN 'ml'
    WHEN 'Lechuga' THEN 'g'
    WHEN 'Masa' THEN 'g'
    WHEN 'Mayonesa' THEN 'ml'
    WHEN 'Mostaza' THEN 'ml'
    WHEN 'Pan' THEN 'pieza'
    WHEN 'Pan de muerto' THEN 'pieza'
    WHEN 'Papas' THEN 'g'
    WHEN 'Pepinillos' THEN 'g'
    WHEN 'Pepperoni' THEN 'g'
    WHEN 'Pollo BBQ' THEN 'g'
    WHEN 'Queso amarillo' THEN 'pieza'
    WHEN 'Queso cheddar' THEN 'g'
    WHEN 'Queso mozzarella' THEN 'g'
    WHEN 'Salsa de tomate' THEN 'ml'
    WHEN 'Tocino' THEN 'g'
    ELSE unidad END,
  stock = CASE nombre
    WHEN 'Aderezo ranch' THEN 2000
    WHEN 'Aguacate' THEN 3000
    WHEN 'Alitas de pollo' THEN 400
    WHEN 'Apio y zanahoria' THEN 2000
    WHEN 'Base de frappé' THEN 8000
    WHEN 'Carne de res' THEN 12000
    WHEN 'Carne molida' THEN 5000
    WHEN 'Catsup' THEN 3000
    WHEN 'Cebolla' THEN 3000
    WHEN 'Champiñones' THEN 2000
    WHEN 'Chispas de chocolate' THEN 1000
    WHEN 'Chocolate caliente' THEN 5000
    WHEN 'Crema batida' THEN 3000
    WHEN 'Elote' THEN 4000
    WHEN 'Fruta de temporada' THEN 3000
    WHEN 'Hielo' THEN NULL
    WHEN 'Jalapeños' THEN 1500
    WHEN 'Jarabe de chocolate' THEN 2000
    WHEN 'Jitomate' THEN 4000
    WHEN 'Leche' THEN 10000
    WHEN 'Lechuga' THEN 3000
    WHEN 'Masa' THEN 10000
    WHEN 'Mayonesa' THEN 3000
    WHEN 'Mostaza' THEN 2000
    WHEN 'Pan' THEN 80
    WHEN 'Pan de muerto' THEN 30
    WHEN 'Papas' THEN 10000
    WHEN 'Pepinillos' THEN 1500
    WHEN 'Pepperoni' THEN 3000
    WHEN 'Pollo BBQ' THEN 4000
    WHEN 'Queso amarillo' THEN 200
    WHEN 'Queso cheddar' THEN 3000
    WHEN 'Queso mozzarella' THEN 6000
    WHEN 'Salsa de tomate' THEN 4000
    WHEN 'Tocino' THEN 2000
    ELSE NULL END,
  stock_minimo = CASE nombre
    WHEN 'Aderezo ranch' THEN 300
    WHEN 'Aguacate' THEN 500
    WHEN 'Alitas de pollo' THEN 60
    WHEN 'Apio y zanahoria' THEN 300
    WHEN 'Base de frappé' THEN 1000
    WHEN 'Carne de res' THEN 2000
    WHEN 'Carne molida' THEN 1000
    WHEN 'Catsup' THEN 500
    WHEN 'Cebolla' THEN 500
    WHEN 'Champiñones' THEN 300
    WHEN 'Chispas de chocolate' THEN 200
    WHEN 'Chocolate caliente' THEN 800
    WHEN 'Crema batida' THEN 500
    WHEN 'Elote' THEN 600
    WHEN 'Fruta de temporada' THEN 500
    WHEN 'Hielo' THEN 0
    WHEN 'Jalapeños' THEN 200
    WHEN 'Jarabe de chocolate' THEN 300
    WHEN 'Jitomate' THEN 600
    WHEN 'Leche' THEN 2000
    WHEN 'Lechuga' THEN 500
    WHEN 'Masa' THEN 2000
    WHEN 'Mayonesa' THEN 500
    WHEN 'Mostaza' THEN 300
    WHEN 'Pan' THEN 15
    WHEN 'Pan de muerto' THEN 5
    WHEN 'Papas' THEN 2000
    WHEN 'Pepinillos' THEN 200
    WHEN 'Pepperoni' THEN 500
    WHEN 'Pollo BBQ' THEN 600
    WHEN 'Queso amarillo' THEN 30
    WHEN 'Queso cheddar' THEN 500
    WHEN 'Queso mozzarella' THEN 1000
    WHEN 'Salsa de tomate' THEN 600
    WHEN 'Tocino' THEN 400
    ELSE 0 END
WHERE @inv_nuevo = 1;

-- Porción por unidad vendida 
UPDATE producto_ingredientes pi JOIN ingredientes i ON i.id = pi.ingrediente_id
   SET pi.cantidad = CASE i.nombre
    WHEN 'Aderezo ranch' THEN 30
    WHEN 'Aguacate' THEN 50
    WHEN 'Alitas de pollo' THEN 10
    WHEN 'Apio y zanahoria' THEN 60
    WHEN 'Base de frappé' THEN 250
    WHEN 'Carne de res' THEN 120
    WHEN 'Carne molida' THEN 100
    WHEN 'Catsup' THEN 15
    WHEN 'Cebolla' THEN 20
    WHEN 'Champiñones' THEN 40
    WHEN 'Chispas de chocolate' THEN 15
    WHEN 'Chocolate caliente' THEN 250
    WHEN 'Crema batida' THEN 40
    WHEN 'Elote' THEN 150
    WHEN 'Fruta de temporada' THEN 100
    WHEN 'Hielo' THEN 150
    WHEN 'Jalapeños' THEN 20
    WHEN 'Jarabe de chocolate' THEN 20
    WHEN 'Jitomate' THEN 30
    WHEN 'Leche' THEN 200
    WHEN 'Lechuga' THEN 20
    WHEN 'Masa' THEN 250
    WHEN 'Mayonesa' THEN 15
    WHEN 'Mostaza' THEN 10
    WHEN 'Pan' THEN 1
    WHEN 'Pan de muerto' THEN 1
    WHEN 'Papas' THEN 200
    WHEN 'Pepinillos' THEN 15
    WHEN 'Pepperoni' THEN 60
    WHEN 'Pollo BBQ' THEN 100
    WHEN 'Queso amarillo' THEN 1
    WHEN 'Queso cheddar' THEN 40
    WHEN 'Queso mozzarella' THEN 120
    WHEN 'Salsa de tomate' THEN 80
    WHEN 'Tocino' THEN 30
    ELSE 1 END
 WHERE @inv_nuevo = 1;
UPDATE producto_extras pe JOIN ingredientes i ON i.id = pe.ingrediente_id
   SET pe.cantidad = CASE i.nombre
    WHEN 'Aderezo ranch' THEN 30
    WHEN 'Aguacate' THEN 50
    WHEN 'Alitas de pollo' THEN 10
    WHEN 'Apio y zanahoria' THEN 60
    WHEN 'Base de frappé' THEN 250
    WHEN 'Carne de res' THEN 120
    WHEN 'Carne molida' THEN 100
    WHEN 'Catsup' THEN 15
    WHEN 'Cebolla' THEN 20
    WHEN 'Champiñones' THEN 40
    WHEN 'Chispas de chocolate' THEN 15
    WHEN 'Chocolate caliente' THEN 250
    WHEN 'Crema batida' THEN 40
    WHEN 'Elote' THEN 150
    WHEN 'Fruta de temporada' THEN 100
    WHEN 'Hielo' THEN 150
    WHEN 'Jalapeños' THEN 20
    WHEN 'Jarabe de chocolate' THEN 20
    WHEN 'Jitomate' THEN 30
    WHEN 'Leche' THEN 200
    WHEN 'Lechuga' THEN 20
    WHEN 'Masa' THEN 250
    WHEN 'Mayonesa' THEN 15
    WHEN 'Mostaza' THEN 10
    WHEN 'Pan' THEN 1
    WHEN 'Pan de muerto' THEN 1
    WHEN 'Papas' THEN 200
    WHEN 'Pepinillos' THEN 15
    WHEN 'Pepperoni' THEN 60
    WHEN 'Pollo BBQ' THEN 100
    WHEN 'Queso amarillo' THEN 1
    WHEN 'Queso cheddar' THEN 40
    WHEN 'Queso mozzarella' THEN 120
    WHEN 'Salsa de tomate' THEN 80
    WHEN 'Tocino' THEN 30
    ELSE 1 END
 WHERE @inv_nuevo = 1;
-- Tamaños
UPDATE tamanos SET factor_receta = CASE nombre
    WHEN 'Mediana' THEN 1.5 WHEN 'Familiar' THEN 2 WHEN 'Grande' THEN 1.5 WHEN 'Botella 2 L' THEN 4
    ELSE 1 END
 WHERE @inv_nuevo = 1;

-- Entrada inicial 
INSERT INTO movimientos_inventario (ingrediente_id, tipo, cantidad, stock_despues, nota)
SELECT id, 'entrada', stock, stock, 'Inventario inicial'
  FROM ingredientes WHERE @inv_nuevo = 1 AND stock IS NOT NULL;

-- REEMBOLSO EN CANCELACIONES
SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'cancelaciones' AND COLUMN_NAME = 'con_reembolso');
SET @sql = IF(@existe = 0, "ALTER TABLE cancelaciones ADD COLUMN con_reembolso TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = se pidió antes de que cocina empezara a prepararlo' AFTER monto", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'cancelaciones' AND COLUMN_NAME = 'monto_reembolso');
SET @sql = IF(@existe = 0, "ALTER TABLE cancelaciones ADD COLUMN monto_reembolso DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Lo que se devuelve al cliente' AFTER con_reembolso", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'cancelaciones' AND COLUMN_NAME = 'medio_reembolso');
SET @sql = IF(@existe = 0, "ALTER TABLE cancelaciones ADD COLUMN medio_reembolso ENUM('efectivo','tarjeta','transferencia') NULL COMMENT 'Mismo medio con que pagó' AFTER monto_reembolso", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

ALTER TABLE cancelaciones MODIFY monto DECIMAL(10,2) NOT NULL COMMENT 'Valor de lo que se cancela';
ALTER TABLE cancelaciones COMMENT = 'Cancelaciones aprobadas por administración: con reembolso si no se había empezado a preparar (US-30)';

-- RESERVAS DE SALÓN
CREATE TABLE IF NOT EXISTS clientes (
  id       INT NOT NULL AUTO_INCREMENT,
  nombre   VARCHAR(100) NOT NULL,
  telefono VARCHAR(20) NOT NULL,
  correo   VARCHAR(100) NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Quien renta y paga (US-51)';

CREATE TABLE IF NOT EXISTS responsables (
  id               INT NOT NULL AUTO_INCREMENT,
  nombre           VARCHAR(100) NOT NULL,
  ine              VARCHAR(20) NOT NULL,
  fecha_nacimiento DATE NOT NULL,
  celular          VARCHAR(20) NOT NULL,
  direccion        VARCHAR(255) NOT NULL,
  firma_archivo    VARCHAR(255) NULL COMMENT 'Se captura en el Sprint 8 con el contrato',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Responsable del evento; puede ser distinto de quien paga (US-45)';

CREATE TABLE IF NOT EXISTS reservas_salon (
  id                INT NOT NULL AUTO_INCREMENT,
  salon_id          INT NOT NULL,
  cliente_id        INT NOT NULL COMMENT 'Quien pagó: solo a él se le devuelve la cuota',
  responsable_id    INT NOT NULL,
  usuario_id        INT NOT NULL COMMENT 'Encargado que registró',
  fecha_evento      DATE NOT NULL,
  personas          INT NOT NULL,
  con_alimentos     TINYINT(1) NOT NULL,
  precio_total      DECIMAL(10,2) NOT NULL,
  anticipo          DECIMAL(10,2) NOT NULL COMMENT '50% o total si faltan 3 días o menos (US-47)',
  fecha_limite_pago DATE NOT NULL,
  cuota_garantia    DECIMAL(10,2) NOT NULL,
  estado_cuota      ENUM('retenida','devuelta','cobrada') NOT NULL DEFAULT 'retenida',
  cargo_danos       DECIMAL(10,2) NOT NULL DEFAULT 0,
  tyc_aceptados_en  DATETIME NOT NULL,
  contrato_pdf      VARCHAR(255) NULL,
  estado            ENUM('apartada','liquidada','realizada','cancelada') NOT NULL DEFAULT 'apartada',
  creada_en         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_reserva_salon_fecha (salon_id, fecha_evento),
  CONSTRAINT fk_res_salon       FOREIGN KEY (salon_id)       REFERENCES salones (id),
  CONSTRAINT fk_res_cliente     FOREIGN KEY (cliente_id)     REFERENCES clientes (id),
  CONSTRAINT fk_res_responsable FOREIGN KEY (responsable_id) REFERENCES responsables (id),
  CONSTRAINT fk_res_usuario     FOREIGN KEY (usuario_id)     REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Renta de un salón en una fecha (US-38 a US-52)';

CREATE TABLE IF NOT EXISTS reserva_brincolines (
  reserva_id   INT NOT NULL,
  brincolin_id INT NOT NULL,
  PRIMARY KEY (reserva_id, brincolin_id),
  CONSTRAINT fk_resbr_reserva   FOREIGN KEY (reserva_id)   REFERENCES reservas_salon (id) ON DELETE CASCADE,
  CONSTRAINT fk_resbr_brincolin FOREIGN KEY (brincolin_id) REFERENCES brincolines (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Brincolines incluidos en la renta del salón (US-44)';

CREATE TABLE IF NOT EXISTS reserva_alimentos (
  id          INT NOT NULL AUTO_INCREMENT,
  reserva_id  INT NOT NULL,
  producto_id INT NOT NULL,
  tamano_id   INT NULL,
  cantidad    INT NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_resal_reserva  FOREIGN KEY (reserva_id)  REFERENCES reservas_salon (id) ON DELETE CASCADE,
  CONSTRAINT fk_resal_producto FOREIGN KEY (producto_id) REFERENCES productos (id),
  CONSTRAINT fk_resal_tamano   FOREIGN KEY (tamano_id)   REFERENCES tamanos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Menú limitado para rentas con alimentos (US-41)';

-- Encargado de salones
INSERT INTO clientes (nombre, telefono, correo)
SELECT 'Cliente de prueba', '4451234567', NULL FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM reservas_salon);
SET @cli = LAST_INSERT_ID();
INSERT INTO responsables (nombre, ine, fecha_nacimiento, celular, direccion)
SELECT 'Responsable de prueba', 'DEMO000000', '1990-01-01', '4451234567', 'Yuriria, Gto.' FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM reservas_salon);
SET @resp = LAST_INSERT_ID();
INSERT INTO reservas_salon (salon_id, cliente_id, responsable_id, usuario_id, fecha_evento, personas, con_alimentos,
                            precio_total, anticipo, fecha_limite_pago, cuota_garantia, tyc_aceptados_en)
SELECT s.id, @cli, @resp, (SELECT MIN(id) FROM usuarios), DATE_ADD(CURDATE(), INTERVAL d.dias DAY), d.personas, 0,
       s.precio_renta, s.precio_renta / 2, DATE_ADD(CURDATE(), INTERVAL d.dias - 2 DAY), s.cuota_garantia, NOW()
  FROM salones s
  JOIN (SELECT 'grande' AS tamano, 6 AS dias, 120 AS personas UNION ALL SELECT 'chico', 13, 30) d ON d.tamano = s.tamano
 WHERE @cli > 0 AND @resp > 0 AND NOT EXISTS (SELECT 1 FROM reservas_salon)
   AND s.id = (SELECT MIN(id) FROM salones s2 WHERE s2.tamano = s.tamano);


SET NAMES utf8mb4;

SET @m4_nuevo = (SELECT COUNT(*) = 0 FROM information_schema.TABLES
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'pagos_reserva');

-- menú de eventos

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'productos' AND COLUMN_NAME = 'en_eventos');
SET @sql = IF(@existe = 0, "ALTER TABLE productos ADD COLUMN en_eventos TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Se ofrece en rentas de salón con alimentos (US-41)' AFTER activo", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'tamanos' AND COLUMN_NAME = 'en_eventos');
SET @sql = IF(@existe = 0, "ALTER TABLE tamanos ADD COLUMN en_eventos TINYINT(1) NOT NULL DEFAULT 1 COMMENT '0 = este tamaño no se ofrece en eventos (refresco en vaso)' AFTER factor_receta", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

UPDATE productos SET en_eventos = 1
 WHERE @m4_nuevo AND nombre IN ('Hamburguesa clásica', 'Hamburguesa de pollo BBQ', 'Pizza', 'Refresco');
UPDATE tamanos t JOIN productos p ON p.id = t.producto_id SET t.en_eventos = 0
 WHERE @m4_nuevo AND p.nombre = 'Refresco' AND t.nombre <> 'Botella 2 L';

-- Responsable

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'responsables' AND COLUMN_NAME = 'firma_imagen');
SET @sql = IF(@existe = 0, "ALTER TABLE responsables ADD COLUMN firma_imagen MEDIUMTEXT NULL COMMENT 'Firma dibujada en pantalla (PNG en base64); no se guarda en una carpeta pública' AFTER direccion", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;


-- Reserva

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'fiesta_menores');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN fiesta_menores TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Fiesta infantil: el responsable cuida que ningún menor salga solo (US-52)' AFTER con_alimentos", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'precio_renta');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN precio_renta DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Renta del salón' AFTER fiesta_menores", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'total_alimentos');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN total_alimentos DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Menú de eventos pedido (US-41)' AFTER precio_renta", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'medio_pago');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN medio_pago ENUM('efectivo','tarjeta','transferencia') NULL COMMENT 'Con qué pagó el apartado y la cuota: por ahí se devuelve (US-49)' AFTER cuota_garantia", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'alimentos_cancelados_en');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN alimentos_cancelados_en DATETIME NULL COMMENT 'Se cancelaron los alimentos antes de prepararlos (US-50)' AFTER contrato_pdf", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'motivo_alimentos');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN motivo_alimentos VARCHAR(255) NULL COMMENT 'Por qué se cancelaron los alimentos' AFTER alimentos_cancelados_en", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'entregado_en');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN entregado_en DATETIME NULL COMMENT 'Se entregó el salón al responsable (US-52)' AFTER motivo_alimentos", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'entregado_por');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN entregado_por INT NULL COMMENT 'Encargado que entregó' AFTER entregado_en", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'recibido_en');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN recibido_en DATETIME NULL COMMENT 'Se recibió el salón al terminar' AFTER entregado_por", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'recibido_por');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN recibido_por INT NULL COMMENT 'Encargado que lo recibió' AFTER recibido_en", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'resultado');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN resultado ENUM('limpio','sucio','danos') NULL COMMENT 'limpio = se devuelve la cuota; sucio = se queda; danos = se queda y se cobra el excedente (US-48)' AFTER recibido_por", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'danos_descripcion');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN danos_descripcion VARCHAR(255) NULL AFTER resultado", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'costo_danos');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD COLUMN costo_danos DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Lo que cuesta reparar; cargo_danos = lo que pasa de la cuota' AFTER danos_descripcion", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND CONSTRAINT_NAME = 'fk_res_entrego');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD CONSTRAINT fk_res_entrego FOREIGN KEY (entregado_por) REFERENCES usuarios (id)", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND CONSTRAINT_NAME = 'fk_res_recibio');
SET @sql = IF(@existe = 0, "ALTER TABLE reservas_salon ADD CONSTRAINT fk_res_recibio FOREIGN KEY (recibido_por) REFERENCES usuarios (id)", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

ALTER TABLE reservas_salon MODIFY estado ENUM('apartada','liquidada','en_curso','realizada','cancelada') NOT NULL DEFAULT 'apartada'
  COMMENT 'apartada → liquidada → en_curso (salón entregado) → realizada (salón recibido)';
ALTER TABLE reservas_salon MODIFY precio_total DECIMAL(10,2) NOT NULL COMMENT 'Renta + alimentos (sin la cuota de garantía)';
ALTER TABLE reservas_salon MODIFY cargo_danos DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Excedente de los daños que se cobra aparte al responsable (US-48)';
UPDATE reservas_salon SET precio_renta = precio_total WHERE precio_renta = 0;

-- Alimentos del evento

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reserva_alimentos' AND COLUMN_NAME = 'estilo_id');
SET @sql = IF(@existe = 0, "ALTER TABLE reserva_alimentos ADD COLUMN estilo_id INT NULL COMMENT 'Sabor de la pizza o del refresco' AFTER producto_id", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reserva_alimentos' AND COLUMN_NAME = 'descripcion');
SET @sql = IF(@existe = 0, "ALTER TABLE reserva_alimentos ADD COLUMN descripcion VARCHAR(160) NOT NULL DEFAULT '' COMMENT 'Como se pidió: Pizza Familiar · Hawaiana' AFTER tamano_id", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reserva_alimentos' AND COLUMN_NAME = 'precio_unitario');
SET @sql = IF(@existe = 0, "ALTER TABLE reserva_alimentos ADD COLUMN precio_unitario DECIMAL(10,2) NOT NULL DEFAULT 0 AFTER cantidad", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reserva_alimentos' AND COLUMN_NAME = 'estado');
SET @sql = IF(@existe = 0, "ALTER TABLE reserva_alimentos ADD COLUMN estado ENUM('pedido','cancelado') NOT NULL DEFAULT 'pedido' AFTER precio_unitario", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @existe = (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reserva_alimentos' AND CONSTRAINT_NAME = 'fk_resal_estilo');
SET @sql = IF(@existe = 0, "ALTER TABLE reserva_alimentos ADD CONSTRAINT fk_resal_estilo FOREIGN KEY (estilo_id) REFERENCES estilos (id)", 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;


-- Pagos de cada reserva 
CREATE TABLE IF NOT EXISTS pagos_reserva (
  id          INT NOT NULL AUTO_INCREMENT,
  reserva_id  INT NOT NULL,
  caja_id     INT NOT NULL COMMENT 'Caja de salones',
  usuario_id  INT NOT NULL COMMENT 'Quién cobró o devolvió',
  concepto    ENUM('apartado','pago_total','liquidacion','cuota','devolucion_cuota','cargo_danos','reembolso_alimentos') NOT NULL,
  monto       DECIMAL(10,2) NOT NULL COMMENT 'Negativo cuando sale dinero (devolución)',
  medio       ENUM('efectivo','tarjeta','transferencia') NOT NULL,
  recibido    DECIMAL(10,2) NULL COMMENT 'Efectivo que entregó',
  cambio      DECIMAL(10,2) NOT NULL DEFAULT 0,
  referencia  VARCHAR(60) NULL COMMENT 'Autorización de tarjeta o folio de transferencia',
  persona     VARCHAR(100) NOT NULL COMMENT 'Quién pagó o a quién se le devolvió',
  creado_en   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_pagres_fecha (creado_en),
  CONSTRAINT fk_pagres_reserva FOREIGN KEY (reserva_id) REFERENCES reservas_salon (id),
  CONSTRAINT fk_pagres_caja    FOREIGN KEY (caja_id)    REFERENCES cajas (id),
  CONSTRAINT fk_pagres_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Dinero que entra o sale por una renta de salón (US-47 a US-51)';

-- Contrato 
CREATE TABLE IF NOT EXISTS contratos_salon (
  reserva_id  INT NOT NULL,
  pdf         MEDIUMBLOB NOT NULL COMMENT 'Contrato con la firma del responsable',
  sha256      CHAR(64) NOT NULL COMMENT 'Huella del archivo: si alguien lo cambia, ya no coincide',
  generado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (reserva_id),
  CONSTRAINT fk_contrato_reserva FOREIGN KEY (reserva_id) REFERENCES reservas_salon (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Contrato PDF firmado de cada renta (US-46)';

UPDATE reservas_salon SET medio_pago = 'efectivo' WHERE medio_pago IS NULL;
INSERT INTO pagos_reserva (reserva_id, caja_id, usuario_id, concepto, monto, medio, recibido, persona, creado_en)
SELECT r.id, 2, r.usuario_id, 'apartado', r.anticipo, 'efectivo', r.anticipo, c.nombre, r.creada_en
  FROM reservas_salon r JOIN clientes c ON c.id = r.cliente_id
 WHERE @m4_nuevo AND NOT EXISTS (SELECT 1 FROM pagos_reserva p WHERE p.reserva_id = r.id);
INSERT INTO pagos_reserva (reserva_id, caja_id, usuario_id, concepto, monto, medio, recibido, persona, creado_en)
SELECT r.id, 2, r.usuario_id, 'cuota', r.cuota_garantia, 'efectivo', r.cuota_garantia, c.nombre, r.creada_en
  FROM reservas_salon r JOIN clientes c ON c.id = r.cliente_id
 WHERE @m4_nuevo AND NOT EXISTS (SELECT 1 FROM pagos_reserva p WHERE p.reserva_id = r.id AND p.concepto = 'cuota');


SET NAMES utf8mb4;
-- Brincolines
ALTER TABLE brincolines MODIFY estado ENUM('disponible','rentado','en_limpieza','en_reparacion','baja') NOT NULL DEFAULT 'disponible'
  COMMENT 'disponible → rentado (instalado) → en_limpieza (recogido) → disponible (Limpieza lo libera)';

CREATE TABLE IF NOT EXISTS rentas_brincolin (
  id                  INT NOT NULL AUTO_INCREMENT,
  brincolin_id        INT NOT NULL,
  cliente_id          INT NOT NULL COMMENT 'Quien renta, paga y firma',
  usuario_id          INT NOT NULL COMMENT 'Encargado que registró la renta',
  fecha               DATE NOT NULL COMMENT 'Día completo de renta: se instala ese día y se recoge al siguiente (US-54, US-58)',
  direccion           VARCHAR(255) NOT NULL COMMENT 'Domicilio donde se instala y donde se recoge (US-55)',
  referencias         VARCHAR(255) NULL COMMENT 'Entre calles, color de la casa…',
  espacio_largo       DECIMAL(5,2) NOT NULL COMMENT 'Largo libre que declara el cliente (US-56)',
  espacio_ancho       DECIMAL(5,2) NOT NULL COMMENT 'Ancho libre que declara el cliente (US-56)',
  toma_corriente      TINYINT(1) NOT NULL COMMENT 'El cliente declara toma de corriente cerca (US-56)',
  terreno_habil       TINYINT(1) NOT NULL COMMENT 'El cliente declara terreno plano y firme (US-56)',
  precio              DECIMAL(10,2) NOT NULL COMMENT 'Renta del día',
  garantia            DECIMAL(10,2) NOT NULL COMMENT 'Se devuelve si regresa en condiciones (US-59)',
  medio_pago          ENUM('efectivo','tarjeta','transferencia') NOT NULL COMMENT 'Con qué pagó: por ahí se devuelve',
  firma_imagen        MEDIUMTEXT NULL COMMENT 'Firma del cliente (PNG en base64)',
  tyc_aceptados_en    DATETIME NULL,
  estado              ENUM('reservada','instalada','no_instalada','recolectada','cancelada') NOT NULL DEFAULT 'reservada',
  estado_garantia     ENUM('retenida','devuelta','cobrada') NOT NULL DEFAULT 'retenida',
  activa              TINYINT(1) GENERATED ALWAYS AS (IF(estado IN ('cancelada','no_instalada'), NULL, 1)) STORED
                      COMMENT 'NULL cuando ya no ocupa el brincolín; sirve para la llave única',
  instalado_en        DATETIME NULL,
  instalado_por       INT NULL,
  motivo_no_instalado VARCHAR(255) NULL COMMENT 'Qué no cumplió el sitio (US-56)',
  recolectado_en      DATETIME NULL,
  recolectado_por     INT NULL,
  creada_en           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_renta_brincolin_activa (brincolin_id, fecha, activa),
  KEY ix_rentab_fecha (fecha),
  CONSTRAINT fk_rentab_brincolin FOREIGN KEY (brincolin_id) REFERENCES brincolines (id),
  CONSTRAINT fk_rentab_cliente   FOREIGN KEY (cliente_id)   REFERENCES clientes (id),
  CONSTRAINT fk_rentab_usuario   FOREIGN KEY (usuario_id)   REFERENCES usuarios (id),
  CONSTRAINT fk_rentab_instalo   FOREIGN KEY (instalado_por)   REFERENCES usuarios (id),
  CONSTRAINT fk_rentab_recogio   FOREIGN KEY (recolectado_por) REFERENCES usuarios (id),
  CONSTRAINT ck_rentab_espacio   CHECK (espacio_largo > 0 AND espacio_ancho > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Renta de brincolín por día a domicilio (US-53 a US-58)';

CREATE TABLE IF NOT EXISTS pagos_renta (
  id          INT NOT NULL AUTO_INCREMENT,
  renta_id    INT NOT NULL,
  caja_id     INT NOT NULL COMMENT 'Caja 3 — Renta de brincolines',
  usuario_id  INT NOT NULL COMMENT 'Quién cobró o devolvió',
  concepto    ENUM('renta','garantia','devolucion_garantia','reembolso_renta','diferencia_cambio','cobro_cambio') NOT NULL,
  monto       DECIMAL(10,2) NOT NULL COMMENT 'Negativo cuando sale dinero',
  medio       ENUM('efectivo','tarjeta','transferencia') NOT NULL,
  recibido    DECIMAL(10,2) NULL,
  cambio      DECIMAL(10,2) NOT NULL DEFAULT 0,
  referencia  VARCHAR(60) NULL,
  persona     VARCHAR(100) NOT NULL COMMENT 'Quién pagó o a quién se le devolvió',
  creado_en   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_pagren_fecha (creado_en),
  CONSTRAINT fk_pagren_renta   FOREIGN KEY (renta_id)   REFERENCES rentas_brincolin (id),
  CONSTRAINT fk_pagren_caja    FOREIGN KEY (caja_id)    REFERENCES cajas (id),
  CONSTRAINT fk_pagren_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Dinero que entra o sale por una renta de brincolín';

CREATE TABLE IF NOT EXISTS contratos_brincolin (
  renta_id    INT NOT NULL,
  pdf         MEDIUMBLOB NOT NULL COMMENT 'Contrato con la firma del cliente, tal como se firmó',
  sha256      CHAR(64) NOT NULL,
  generado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (renta_id),
  CONSTRAINT fk_contratob_renta FOREIGN KEY (renta_id) REFERENCES rentas_brincolin (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Contrato PDF firmado de cada renta de brincolín (US-57)';


SET NAMES utf8mb4;
-- brincolines limpieza
ALTER TABLE reservas_salon MODIFY estado ENUM('apartada','liquidada','en_curso','en_revision','realizada','cancelada') NOT NULL DEFAULT 'apartada'
  COMMENT 'apartada → liquidada → en_curso (entregado) → en_revision (devuelto, Limpieza lo revisa) → realizada';

CREATE TABLE IF NOT EXISTS tareas_limpieza (
  id            INT NOT NULL AUTO_INCREMENT,
  tipo          ENUM('salon','brincolin') NOT NULL,
  reserva_id    INT NULL COMMENT 'Salón que se devolvió',
  renta_id      INT NULL COMMENT 'Renta de la que regresó el brincolín',
  brincolin_id  INT NULL COMMENT 'Brincolín a revisar (también al volver de reparación)',
  origen        VARCHAR(120) NOT NULL COMMENT 'Por qué se creó: fin de evento, recolección, reparación…',
  estado        ENUM('pendiente','liberado','con_danos') NOT NULL DEFAULT 'pendiente',
  resultado     ENUM('limpio','sucio','danos') NULL,
  observaciones VARCHAR(255) NULL,
  costo_danos   DECIMAL(10,2) NOT NULL DEFAULT 0,
  creada_en     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  creada_por    INT NULL,
  revisado_por  INT NULL,
  liberado_en   DATETIME NULL,
  PRIMARY KEY (id),
  KEY ix_limp_estado (estado),
  CONSTRAINT fk_limp_reserva   FOREIGN KEY (reserva_id)   REFERENCES reservas_salon (id),
  CONSTRAINT fk_limp_renta     FOREIGN KEY (renta_id)     REFERENCES rentas_brincolin (id),
  CONSTRAINT fk_limp_brincolin FOREIGN KEY (brincolin_id) REFERENCES brincolines (id),
  CONSTRAINT fk_limp_creo      FOREIGN KEY (creada_por)   REFERENCES usuarios (id),
  CONSTRAINT fk_limp_reviso    FOREIGN KEY (revisado_por) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Salones y brincolines por limpiar e inspeccionar antes de liberarlos (US-63 a US-65)';

CREATE TABLE IF NOT EXISTS incidencias (
  id                     INT NOT NULL AUTO_INCREMENT,
  renta_id               INT NULL,
  reserva_id             INT NULL,
  brincolin_id           INT NULL COMMENT 'Brincolín que se dañó',
  usuario_id             INT NOT NULL COMMENT 'Quién la registró',
  tipo                   ENUM('falla_empresa','dano_cliente','cancelacion_cliente','cambio_cliente') NOT NULL,
  descripcion            VARCHAR(255) NOT NULL,
  accion                 ENUM('pendiente','reembolso','reagenda','cambio','ninguna') NOT NULL,
  brincolin_reemplazo_id INT NULL COMMENT 'Modelo al que se cambió (US-60, US-61)',
  fecha_nueva            DATE NULL COMMENT 'Nueva fecha al reagendar',
  monto_devuelto         DECIMAL(10,2) NOT NULL DEFAULT 0,
  monto_cobrado          DECIMAL(10,2) NOT NULL DEFAULT 0,
  registrada_en          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  resuelta_en            DATETIME NULL,
  resuelta_por           INT NULL,
  PRIMARY KEY (id),
  KEY ix_inc_pendiente (accion),
  CONSTRAINT fk_inc_renta     FOREIGN KEY (renta_id)     REFERENCES rentas_brincolin (id),
  CONSTRAINT fk_inc_reserva   FOREIGN KEY (reserva_id)   REFERENCES reservas_salon (id),
  CONSTRAINT fk_inc_brincolin FOREIGN KEY (brincolin_id) REFERENCES brincolines (id),
  CONSTRAINT fk_inc_usuario   FOREIGN KEY (usuario_id)   REFERENCES usuarios (id),
  CONSTRAINT fk_inc_reemplazo FOREIGN KEY (brincolin_reemplazo_id) REFERENCES brincolines (id),
  CONSTRAINT fk_inc_resolvio  FOREIGN KEY (resuelta_por) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Daños, fallas de la empresa, cancelaciones y cambios de brincolín (US-59 a US-62)';

INSERT INTO tareas_limpieza (tipo, brincolin_id, renta_id, origen)
SELECT 'brincolin', b.id,
       (SELECT r.id FROM rentas_brincolin r WHERE r.brincolin_id = b.id AND r.estado = 'recolectada' AND r.estado_garantia = 'retenida' ORDER BY r.fecha DESC LIMIT 1),
       'Estaba en limpieza al instalar la migración 009'
  FROM brincolines b
 WHERE b.estado = 'en_limpieza'
   AND NOT EXISTS (SELECT 1 FROM tareas_limpieza t WHERE t.brincolin_id = b.id AND t.estado = 'pendiente');

CREATE TABLE IF NOT EXISTS turnos_caja (
  id               INT NOT NULL AUTO_INCREMENT,
  caja_id          INT NOT NULL,
  usuario_id       INT NOT NULL COMMENT 'Cajero que abrió el turno',
  fondo_inicial    DECIMAL(10,2) NOT NULL COMMENT 'Cambio con el que abre, contado físicamente (US-67)',
  abierto_en       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado           ENUM('abierto','cerrado') NOT NULL DEFAULT 'abierto',
  activa           TINYINT GENERATED ALWAYS AS (IF(estado = 'abierto', 1, NULL)) STORED,
  PRIMARY KEY (id),
  UNIQUE KEY uq_turno_abierto (caja_id, activa),
  KEY ix_turno_fecha (abierto_en),
  CONSTRAINT fk_turno_caja    FOREIGN KEY (caja_id)    REFERENCES cajas (id),
  CONSTRAINT fk_turno_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Apertura de caja con fondo inicial; el arqueo y el corte llegan en el Sprint 12';

-- préstamos y vales a empleados 
CREATE TABLE IF NOT EXISTS movimientos_caja (
  id             INT NOT NULL AUTO_INCREMENT,
  caja_id        INT NOT NULL,
  turno_id       INT NOT NULL COMMENT 'Turno abierto cuando se registró',
  usuario_id     INT NOT NULL COMMENT 'Quién lo registró',
  clase          ENUM('prestamo','vale','gasto','ingreso') NOT NULL,
  monto          DECIMAL(10,2) NOT NULL COMMENT 'Negativo cuando sale dinero',
  medio          ENUM('efectivo','tarjeta','transferencia') NOT NULL DEFAULT 'efectivo',
  concepto       VARCHAR(150) NOT NULL,
  responsable_id INT NULL COMMENT 'Empleado que recibe el préstamo o el vale',
  creado_en      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_movcaja_fecha (caja_id, creado_en),
  CONSTRAINT fk_movcaja_caja        FOREIGN KEY (caja_id)        REFERENCES cajas (id),
  CONSTRAINT fk_movcaja_turno       FOREIGN KEY (turno_id)       REFERENCES turnos_caja (id),
  CONSTRAINT fk_movcaja_usuario     FOREIGN KEY (usuario_id)     REFERENCES usuarios (id),
  CONSTRAINT fk_movcaja_responsable FOREIGN KEY (responsable_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Préstamos, vales, gastos e ingresos extras de cada caja (US-69)';

SET @ix := (SELECT COUNT(*) FROM information_schema.STATISTICS
             WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comandas' AND INDEX_NAME = 'ix_comandas_caja_fecha');
SET @sql := IF(@ix = 0, 'ALTER TABLE comandas ADD KEY ix_comandas_caja_fecha (caja_id, creada_en)', 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @ix := (SELECT COUNT(*) FROM information_schema.STATISTICS
             WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'pagos_reserva' AND INDEX_NAME = 'ix_pagres_caja_fecha');
SET @sql := IF(@ix = 0, 'ALTER TABLE pagos_reserva ADD KEY ix_pagres_caja_fecha (caja_id, creado_en)', 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @ix := (SELECT COUNT(*) FROM information_schema.STATISTICS
             WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'pagos_renta' AND INDEX_NAME = 'ix_pagren_caja_fecha');
SET @sql := IF(@ix = 0, 'ALTER TABLE pagos_renta ADD KEY ix_pagren_caja_fecha (caja_id, creado_en)', 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- Libro único de movimientos de las tres cajas
CREATE OR REPLACE VIEW v_movimientos_caja AS
SELECT 'comanda' COLLATE utf8mb4_unicode_ci AS origen, co.id AS origen_id, co.caja_id,
       'venta' COLLATE utf8mb4_unicode_ci AS tipo, 'venta_snacks' COLLATE utf8mb4_unicode_ci AS concepto,
       co.total AS monto, co.medio_pago COLLATE utf8mb4_unicode_ci AS medio,
       COALESCE(co.cliente_nombre, IF(co.para_llevar = 1, 'Para llevar', 'Mesa')) COLLATE utf8mb4_unicode_ci AS persona,
       co.usuario_id, co.creada_en AS creado_en, CONCAT('Comanda #', co.folio) COLLATE utf8mb4_unicode_ci AS referencia
  FROM comandas co
UNION ALL
SELECT 'cancelacion' COLLATE utf8mb4_unicode_ci, k.id, co.caja_id,
       'devolucion' COLLATE utf8mb4_unicode_ci, 'reembolso_snacks' COLLATE utf8mb4_unicode_ci,
       -k.monto_reembolso, k.medio_reembolso COLLATE utf8mb4_unicode_ci,
       COALESCE(co.cliente_nombre, IF(co.para_llevar = 1, 'Para llevar', 'Mesa')) COLLATE utf8mb4_unicode_ci,
       k.autorizo_id, k.resuelta_en, CONCAT('Comanda #', co.folio) COLLATE utf8mb4_unicode_ci
  FROM cancelaciones k JOIN comandas co ON co.id = k.comanda_id
 WHERE k.estado = 'aprobada' AND k.monto_reembolso > 0
UNION ALL
SELECT 'reserva' COLLATE utf8mb4_unicode_ci, p.id, p.caja_id,
       (CASE WHEN p.concepto = 'cuota' THEN 'cuota' WHEN p.concepto = 'cargo_danos' THEN 'cargo'
             WHEN p.monto < 0 THEN 'devolucion' ELSE 'venta' END) COLLATE utf8mb4_unicode_ci,
       p.concepto COLLATE utf8mb4_unicode_ci, p.monto, p.medio COLLATE utf8mb4_unicode_ci, p.persona COLLATE utf8mb4_unicode_ci,
       p.usuario_id, p.creado_en, CONCAT('R-', LPAD(p.reserva_id, 4, '0')) COLLATE utf8mb4_unicode_ci
  FROM pagos_reserva p
UNION ALL
SELECT 'renta' COLLATE utf8mb4_unicode_ci, p.id, p.caja_id,
       (CASE WHEN p.concepto = 'garantia' THEN 'garantia' WHEN p.monto < 0 THEN 'devolucion' ELSE 'venta' END) COLLATE utf8mb4_unicode_ci,
       p.concepto COLLATE utf8mb4_unicode_ci, p.monto, p.medio COLLATE utf8mb4_unicode_ci, p.persona COLLATE utf8mb4_unicode_ci,
       p.usuario_id, p.creado_en, CONCAT('B-', LPAD(p.renta_id, 4, '0')) COLLATE utf8mb4_unicode_ci
  FROM pagos_renta p
UNION ALL
SELECT 'extra' COLLATE utf8mb4_unicode_ci, m.id, m.caja_id, 'extra' COLLATE utf8mb4_unicode_ci,
       m.clase COLLATE utf8mb4_unicode_ci, m.monto, m.medio COLLATE utf8mb4_unicode_ci,
       COALESCE(r.nombre, u.nombre) COLLATE utf8mb4_unicode_ci, m.usuario_id, m.creado_en, m.concepto COLLATE utf8mb4_unicode_ci
  FROM movimientos_caja m
  JOIN usuarios u ON u.id = m.usuario_id
  LEFT JOIN usuarios r ON r.id = m.responsable_id;

INSERT IGNORE INTO rol_modulos (rol_id, modulo)
SELECT r.id, 'cajas' FROM roles r
 WHERE r.nombre IN ('Cajero de snacks', 'Encargado de salones', 'Encargado de brincolines');

-- Columnas del cierre del turno 
SET @t := 'turnos_caja';
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = 'cerrado_en');
SET @sql := IF(@c = 0, "ALTER TABLE turnos_caja
    ADD COLUMN cerrado_en          DATETIME NULL AFTER estado,
    ADD COLUMN cerrado_por         INT NULL COMMENT 'Quién hizo el corte (el cajero o un administrador)' AFTER cerrado_en,
    ADD COLUMN efectivo_esperado   DECIMAL(10,2) NULL COMMENT 'Fondo + efectivo que entró − efectivo que salió' AFTER cerrado_por,
    ADD COLUMN efectivo_contado    DECIMAL(10,2) NULL COMMENT 'Arqueo: lo que había en el cajón (US-70)' AFTER efectivo_esperado,
    ADD COLUMN diferencia          DECIMAL(10,2) NULL COMMENT 'Contado − esperado: negativo = faltante, positivo = sobrante' AFTER efectivo_contado,
    ADD COLUMN total_tarjeta       DECIMAL(10,2) NULL COMMENT 'Corte (US-71)' AFTER diferencia,
    ADD COLUMN total_transferencia DECIMAL(10,2) NULL COMMENT 'Corte (US-71)' AFTER total_tarjeta,
    ADD COLUMN observaciones       VARCHAR(255) NULL COMMENT 'Explicación de la diferencia' AFTER total_transferencia,
    ADD CONSTRAINT fk_turno_cerro FOREIGN KEY (cerrado_por) REFERENCES usuarios (id)", 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

CREATE TABLE IF NOT EXISTS arqueos (
  id                INT NOT NULL AUTO_INCREMENT,
  turno_id          INT NOT NULL,
  usuario_id        INT NOT NULL COMMENT 'Quién contó',
  tipo              ENUM('parcial','cierre') NOT NULL,
  efectivo_esperado DECIMAL(10,2) NOT NULL COMMENT 'Lo que dice el sistema',
  efectivo_contado  DECIMAL(10,2) NOT NULL COMMENT 'Lo que se contó en el cajón',
  diferencia        DECIMAL(10,2) NOT NULL COMMENT 'Contado − esperado',
  observaciones     VARCHAR(255) NULL,
  creado_en         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_arqueo_turno   FOREIGN KEY (turno_id)   REFERENCES turnos_caja (id),
  CONSTRAINT fk_arqueo_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Efectivo contado contra el sistema, con la diferencia registrada (US-70)';

SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'movimientos_caja' AND COLUMN_NAME = 'estado');
SET @sql := IF(@c = 0, "ALTER TABLE movimientos_caja
    ADD COLUMN estado         ENUM('pendiente','aprobado','rechazado') NOT NULL DEFAULT 'aprobado' AFTER responsable_id,
    ADD COLUMN autorizado_por INT NULL COMMENT 'Administrador que lo aprobó o rechazó' AFTER estado,
    ADD COLUMN autorizado_en  DATETIME NULL AFTER autorizado_por,
    ADD COLUMN motivo_rechazo VARCHAR(150) NULL AFTER autorizado_en,
    ADD KEY ix_movcaja_estado (estado),
    ADD CONSTRAINT fk_movcaja_autorizo FOREIGN KEY (autorizado_por) REFERENCES usuarios (id)", 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

CREATE OR REPLACE VIEW v_movimientos_caja AS
SELECT 'comanda' COLLATE utf8mb4_unicode_ci AS origen, co.id AS origen_id, co.caja_id,
       'venta' COLLATE utf8mb4_unicode_ci AS tipo, 'venta_snacks' COLLATE utf8mb4_unicode_ci AS concepto,
       co.total AS monto, co.medio_pago COLLATE utf8mb4_unicode_ci AS medio,
       COALESCE(co.cliente_nombre, IF(co.para_llevar = 1, 'Para llevar', 'Mesa')) COLLATE utf8mb4_unicode_ci AS persona,
       co.usuario_id, co.creada_en AS creado_en, CONCAT('Comanda #', co.folio) COLLATE utf8mb4_unicode_ci AS referencia
  FROM comandas co
UNION ALL
SELECT 'cancelacion' COLLATE utf8mb4_unicode_ci, k.id, co.caja_id,
       'devolucion' COLLATE utf8mb4_unicode_ci, 'reembolso_snacks' COLLATE utf8mb4_unicode_ci,
       -k.monto_reembolso, k.medio_reembolso COLLATE utf8mb4_unicode_ci,
       COALESCE(co.cliente_nombre, IF(co.para_llevar = 1, 'Para llevar', 'Mesa')) COLLATE utf8mb4_unicode_ci,
       k.autorizo_id, k.resuelta_en, CONCAT('Comanda #', co.folio) COLLATE utf8mb4_unicode_ci
  FROM cancelaciones k JOIN comandas co ON co.id = k.comanda_id
 WHERE k.estado = 'aprobada' AND k.monto_reembolso > 0
UNION ALL
SELECT 'reserva' COLLATE utf8mb4_unicode_ci, p.id, p.caja_id,
       (CASE WHEN p.concepto = 'cuota' THEN 'cuota' WHEN p.concepto = 'cargo_danos' THEN 'cargo'
             WHEN p.monto < 0 THEN 'devolucion' ELSE 'venta' END) COLLATE utf8mb4_unicode_ci,
       p.concepto COLLATE utf8mb4_unicode_ci, p.monto, p.medio COLLATE utf8mb4_unicode_ci, p.persona COLLATE utf8mb4_unicode_ci,
       p.usuario_id, p.creado_en, CONCAT('R-', LPAD(p.reserva_id, 4, '0')) COLLATE utf8mb4_unicode_ci
  FROM pagos_reserva p
UNION ALL
SELECT 'renta' COLLATE utf8mb4_unicode_ci, p.id, p.caja_id,
       (CASE WHEN p.concepto = 'garantia' THEN 'garantia' WHEN p.monto < 0 THEN 'devolucion' ELSE 'venta' END) COLLATE utf8mb4_unicode_ci,
       p.concepto COLLATE utf8mb4_unicode_ci, p.monto, p.medio COLLATE utf8mb4_unicode_ci, p.persona COLLATE utf8mb4_unicode_ci,
       p.usuario_id, p.creado_en, CONCAT('B-', LPAD(p.renta_id, 4, '0')) COLLATE utf8mb4_unicode_ci
  FROM pagos_renta p
UNION ALL
SELECT 'extra' COLLATE utf8mb4_unicode_ci, m.id, m.caja_id, 'extra' COLLATE utf8mb4_unicode_ci,
       m.clase COLLATE utf8mb4_unicode_ci, m.monto, m.medio COLLATE utf8mb4_unicode_ci,
       COALESCE(r.nombre, u.nombre) COLLATE utf8mb4_unicode_ci, m.usuario_id,
       COALESCE(m.autorizado_en, m.creado_en), m.concepto COLLATE utf8mb4_unicode_ci
  FROM movimientos_caja m
  JOIN usuarios u ON u.id = m.usuario_id
  LEFT JOIN usuarios r ON r.id = m.responsable_id
 WHERE m.estado = 'aprobado';

-- hola
CREATE TABLE IF NOT EXISTS horario_cajas (
  id         INT NOT NULL AUTO_INCREMENT,
  dia_semana ENUM('lunes','martes','miercoles','jueves','viernes','sabado','domingo') NOT NULL,
  caja_id    INT NOT NULL,
  usuario_id INT NOT NULL,
  creado_en  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_horario_caja_dia (dia_semana, caja_id),
  UNIQUE KEY uq_horario_usuario_dia (dia_semana, usuario_id) COMMENT 'Una persona, una sola caja por día',
  CONSTRAINT fk_horario_caja    FOREIGN KEY (caja_id)    REFERENCES cajas (id),
  CONSTRAINT fk_horario_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Horario semanal por defecto de cajas (Sprint 13)';

-- Cambio forzoso 
CREATE TABLE IF NOT EXISTS horario_excepciones (
  id         INT NOT NULL AUTO_INCREMENT,
  fecha      DATE NOT NULL,
  caja_id    INT NOT NULL,
  usuario_id INT NULL,
  motivo     VARCHAR(200) NOT NULL,
  creado_por INT NOT NULL COMMENT 'Administrador que forzó el cambio',
  creado_en  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_excepcion_fecha_caja (fecha, caja_id),
  CONSTRAINT fk_excepcion_caja    FOREIGN KEY (caja_id)    REFERENCES cajas (id),
  CONSTRAINT fk_excepcion_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id),
  CONSTRAINT fk_excepcion_admin   FOREIGN KEY (creado_por) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Cambio forzoso del horario para una fecha concreta, con motivo (Sprint 13)';

-- Costo promedio 
SET @c := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ingredientes' AND COLUMN_NAME = 'costo_promedio');
SET @sql := IF(@c = 0, "ALTER TABLE ingredientes ADD COLUMN costo_promedio DECIMAL(10,2) NULL COMMENT 'Costo promedio ponderado por unidad, de las compras' AFTER stock_minimo", 'DO 0');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- Compras de insumos
CREATE TABLE IF NOT EXISTS compras_insumos (
  id             INT NOT NULL AUTO_INCREMENT,
  ingrediente_id INT NOT NULL,
  cantidad       DECIMAL(12,2) NOT NULL COMMENT 'En la unidad del ingrediente',
  costo_total    DECIMAL(10,2) NOT NULL,
  proveedor      VARCHAR(120) NULL,
  usuario_id     INT NOT NULL COMMENT 'Quién hizo la compra',
  creado_en      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_compras_fecha (creado_en),
  CONSTRAINT fk_compra_ingrediente FOREIGN KEY (ingrediente_id) REFERENCES ingredientes (id),
  CONSTRAINT fk_compra_usuario     FOREIGN KEY (usuario_id)     REFERENCES usuarios (id),
  CONSTRAINT ck_compra_cantidad CHECK (cantidad > 0),
  CONSTRAINT ck_compra_costo    CHECK (costo_total > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Compras de ingredientes para reponer inventario; siempre con cargo a administración (Sprint 13)';

-- Bitácora 
CREATE TABLE IF NOT EXISTS bitacora_admin (
  id        INT NOT NULL AUTO_INCREMENT,
  admin_id  INT NOT NULL,
  accion    VARCHAR(40) NOT NULL COMMENT 'cerrar_turno_forzado | reasignar_horario',
  objeto    VARCHAR(40) NOT NULL COMMENT 'Tabla u objeto afectado',
  objeto_id INT NULL,
  motivo    VARCHAR(255) NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_bitacora_fecha (creado_en),
  CONSTRAINT fk_bitacora_admin FOREIGN KEY (admin_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Qué forzó el administrador, cuándo y por qué (Sprint 13)';

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS gastos_admin (
  id INT NOT NULL AUTO_INCREMENT,
  concepto ENUM('compra_brincolin','compra_salon','reparacion_brincolin') NOT NULL,
  monto DECIMAL(10,2) NOT NULL,
  brincolin_id INT NULL,
  salon_id INT NULL,
  descripcion VARCHAR(200) NOT NULL COMMENT 'Qué se compró o reparó; guarda el nombre por si luego se elimina',
  usuario_id INT NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_gasto_fecha (creado_en),
  CONSTRAINT fk_gasto_brincolin FOREIGN KEY (brincolin_id) REFERENCES brincolines (id) ON DELETE SET NULL,
  CONSTRAINT fk_gasto_salon FOREIGN KEY (salon_id) REFERENCES salones (id) ON DELETE SET NULL,
  CONSTRAINT fk_gasto_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Gastos con cargo a administración (nunca a una caja)';

-- Cancelación de la reserva de salón
SET @hay := (SELECT COUNT(*) FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'cancelada_en');
SET @sql := IF(@hay = 0,
  'ALTER TABLE reservas_salon
     ADD COLUMN cancelada_en DATETIME NULL,
     ADD COLUMN cancelada_por INT NULL,
     ADD COLUMN motivo_cancelacion VARCHAR(255) NULL,
     ADD CONSTRAINT fk_reserva_cancelo FOREIGN KEY (cancelada_por) REFERENCES usuarios (id)',
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @hay := (SELECT COUNT(*) FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'activa');
SET @sql := IF(@hay = 0,
  "ALTER TABLE reservas_salon ADD COLUMN activa TINYINT(1) GENERATED ALWAYS AS (IF(estado = 'cancelada', NULL, 1)) STORED",
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @vieja := (SELECT COUNT(*) FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND INDEX_NAME = 'uq_reserva_salon_fecha');
SET @sql := IF(@vieja > 0,
  'ALTER TABLE reservas_salon DROP INDEX uq_reserva_salon_fecha, ADD UNIQUE KEY uq_reserva_salon_activa (salon_id, fecha_evento, activa)',
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET NAMES utf8mb4;

SET @hay := (SELECT COUNT(*) FROM information_schema.STATISTICS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'horario_cajas' AND INDEX_NAME = 'uq_horario_caja_dia');
SET @sql := IF(@hay > 0, 'ALTER TABLE horario_cajas DROP INDEX uq_horario_caja_dia, ADD KEY ix_horario_caja_dia (dia_semana, caja_id)', 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;


SET @tiene := (SELECT COLUMN_TYPE LIKE '%''abono''%' FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'movimientos_caja' AND COLUMN_NAME = 'clase');
SET @sql := IF(@tiene = 0,
  "ALTER TABLE movimientos_caja MODIFY COLUMN clase ENUM('prestamo','vale','gasto','ingreso','abono') NOT NULL",
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

-- descuento de nómina
CREATE TABLE IF NOT EXISTS descuentos_nomina (
  id INT NOT NULL AUTO_INCREMENT,
  empleado_id INT NOT NULL,
  monto DECIMAL(10,2) NOT NULL,
  nota VARCHAR(150) NOT NULL,
  usuario_id INT NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_descuento_empleado (empleado_id),
  CONSTRAINT fk_descuento_empleado FOREIGN KEY (empleado_id) REFERENCES usuarios (id),
  CONSTRAINT fk_descuento_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Abonos a préstamos descontados del sueldo (sin caja)';

SET @hay := (SELECT COUNT(*) FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comandas' AND COLUMN_NAME = 'mesa_id');
SET @sql := IF(@hay > 0,
  'SELECT COUNT(*) INTO @distintas FROM comandas co JOIN cuentas cu ON cu.id = co.cuenta_id
    WHERE NOT (co.mesa_id <=> cu.mesa_id) OR co.para_llevar <> cu.para_llevar',
  'SELECT 0 INTO @distintas');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;
SET @fk := (SELECT CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE
             WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comandas' AND COLUMN_NAME = 'mesa_id'
               AND REFERENCED_TABLE_NAME IS NOT NULL LIMIT 1);
SET @sql := IF(@hay > 0 AND @distintas = 0,
  CONCAT('ALTER TABLE comandas ', IF(@fk IS NULL, '', CONCAT('DROP FOREIGN KEY ', @fk, ', ')), 'DROP COLUMN mesa_id, DROP COLUMN para_llevar'),
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;
SELECT IF(@hay > 0 AND @distintas > 0,
          CONCAT('AVISO: ', @distintas, ' comanda(s) tienen otra mesa que su cuenta; comandas.mesa_id se dejó como estaba'),
          'comandas: mesa y para llevar ahora vienen de la cuenta') AS paso_1;

-- avisos_recepcion
SET @hay := (SELECT COUNT(*) FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'avisos_recepcion' AND COLUMN_NAME = 'folio');
SET @sql := IF(@hay > 0, 'ALTER TABLE avisos_recepcion DROP COLUMN folio, DROP COLUMN destino', 'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @gen := (SELECT EXTRA LIKE '%GENERATED%' FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reservas_salon' AND COLUMN_NAME = 'precio_total');
SELECT COUNT(*) INTO @mal FROM reservas_salon WHERE precio_total <> precio_renta + IF(con_alimentos = 1, total_alimentos, 0);
SET @sql := IF(@gen = 0 AND @mal = 0,
  'ALTER TABLE reservas_salon DROP COLUMN precio_total,
     ADD COLUMN precio_total DECIMAL(10,2) GENERATED ALWAYS AS (precio_renta + IF(con_alimentos = 1, total_alimentos, 0)) VIRTUAL AFTER total_alimentos',
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;
SELECT IF(@gen = 0 AND @mal > 0, CONCAT('AVISO: ', @mal, ' reserva(s) con un precio total que no cuadra; se dejó como estaba'), 'reservas_salon.precio_total: calculada') AS paso_3a;

-- turnos_caja.diferencia
SET @gen := (SELECT EXTRA LIKE '%GENERATED%' FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'turnos_caja' AND COLUMN_NAME = 'diferencia');
SELECT COUNT(*) INTO @mal FROM turnos_caja WHERE NOT (diferencia <=> efectivo_contado - efectivo_esperado);
SET @sql := IF(@gen = 0 AND @mal = 0,
  'ALTER TABLE turnos_caja DROP COLUMN diferencia,
     ADD COLUMN diferencia DECIMAL(10,2) GENERATED ALWAYS AS (efectivo_contado - efectivo_esperado) VIRTUAL AFTER efectivo_contado',
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;
SELECT IF(@gen = 0 AND @mal > 0, CONCAT('AVISO: ', @mal, ' turno(s) con una diferencia que no cuadra; se dejó como estaba'), 'turnos_caja.diferencia: calculada') AS paso_3b;

-- arqueos.diferencia
SET @gen := (SELECT EXTRA LIKE '%GENERATED%' FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'arqueos' AND COLUMN_NAME = 'diferencia');
SELECT COUNT(*) INTO @mal FROM arqueos WHERE diferencia <> efectivo_contado - efectivo_esperado;
SET @sql := IF(@gen = 0 AND @mal = 0,
  'ALTER TABLE arqueos DROP COLUMN diferencia,
     ADD COLUMN diferencia DECIMAL(10,2) GENERATED ALWAYS AS (efectivo_contado - efectivo_esperado) VIRTUAL AFTER efectivo_contado',
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;
SELECT IF(@gen = 0 AND @mal > 0, CONCAT('AVISO: ', @mal, ' arqueo(s) con una diferencia que no cuadra; se dejó como estaba'), 'arqueos.diferencia: calculada') AS paso_3c;

-- comandas.cambio
SET @gen := (SELECT EXTRA LIKE '%GENERATED%' FROM information_schema.COLUMNS
              WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comandas' AND COLUMN_NAME = 'cambio');
SELECT COUNT(*) INTO @mal FROM comandas WHERE cambio <> recibido - total;
SET @sql := IF(@gen = 0 AND @mal = 0,
  'ALTER TABLE comandas DROP COLUMN cambio,
     ADD COLUMN cambio DECIMAL(10,2) GENERATED ALWAYS AS (recibido - total) VIRTUAL AFTER recibido',
  'DO 0');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;
SELECT IF(@gen = 0 AND @mal > 0, CONCAT('AVISO: ', @mal, ' comanda(s) con un cambio que no cuadra; se dejó como estaba'), 'comandas.cambio: calculada') AS paso_3d;

CREATE OR REPLACE VIEW v_movimientos_caja AS
SELECT 'comanda' COLLATE utf8mb4_unicode_ci AS origen, co.id AS origen_id, co.caja_id,
       'venta' COLLATE utf8mb4_unicode_ci AS tipo, 'venta_snacks' COLLATE utf8mb4_unicode_ci AS concepto,
       co.total AS monto, co.medio_pago COLLATE utf8mb4_unicode_ci AS medio,
       COALESCE(co.cliente_nombre, IF(cu.para_llevar = 1, 'Para llevar', 'Mesa')) COLLATE utf8mb4_unicode_ci AS persona,
       co.usuario_id, co.creada_en AS creado_en, CONCAT('Comanda #', co.folio) COLLATE utf8mb4_unicode_ci AS referencia
  FROM comandas co
  JOIN cuentas cu ON cu.id = co.cuenta_id
UNION ALL
SELECT 'cancelacion' COLLATE utf8mb4_unicode_ci, k.id, co.caja_id,
       'devolucion' COLLATE utf8mb4_unicode_ci, 'reembolso_snacks' COLLATE utf8mb4_unicode_ci,
       -k.monto_reembolso, k.medio_reembolso COLLATE utf8mb4_unicode_ci,
       COALESCE(co.cliente_nombre, IF(cu.para_llevar = 1, 'Para llevar', 'Mesa')) COLLATE utf8mb4_unicode_ci,
       k.autorizo_id, k.resuelta_en, CONCAT('Comanda #', co.folio) COLLATE utf8mb4_unicode_ci
  FROM cancelaciones k JOIN comandas co ON co.id = k.comanda_id JOIN cuentas cu ON cu.id = co.cuenta_id
 WHERE k.estado = 'aprobada' AND k.monto_reembolso > 0
UNION ALL
SELECT 'reserva' COLLATE utf8mb4_unicode_ci, p.id, p.caja_id,
       (CASE WHEN p.concepto = 'cuota' THEN 'cuota' WHEN p.concepto = 'cargo_danos' THEN 'cargo'
             WHEN p.monto < 0 THEN 'devolucion' ELSE 'venta' END) COLLATE utf8mb4_unicode_ci,
       p.concepto COLLATE utf8mb4_unicode_ci, p.monto, p.medio COLLATE utf8mb4_unicode_ci, p.persona COLLATE utf8mb4_unicode_ci,
       p.usuario_id, p.creado_en, CONCAT('R-', LPAD(p.reserva_id, 4, '0')) COLLATE utf8mb4_unicode_ci
  FROM pagos_reserva p
UNION ALL
SELECT 'renta' COLLATE utf8mb4_unicode_ci, p.id, p.caja_id,
       (CASE WHEN p.concepto = 'garantia' THEN 'garantia' WHEN p.monto < 0 THEN 'devolucion' ELSE 'venta' END) COLLATE utf8mb4_unicode_ci,
       p.concepto COLLATE utf8mb4_unicode_ci, p.monto, p.medio COLLATE utf8mb4_unicode_ci, p.persona COLLATE utf8mb4_unicode_ci,
       p.usuario_id, p.creado_en, CONCAT('B-', LPAD(p.renta_id, 4, '0')) COLLATE utf8mb4_unicode_ci
  FROM pagos_renta p
UNION ALL
SELECT 'extra' COLLATE utf8mb4_unicode_ci, m.id, m.caja_id, 'extra' COLLATE utf8mb4_unicode_ci,
       m.clase COLLATE utf8mb4_unicode_ci, m.monto, m.medio COLLATE utf8mb4_unicode_ci,
       COALESCE(r.nombre, u.nombre) COLLATE utf8mb4_unicode_ci, m.usuario_id,
       COALESCE(m.autorizado_en, m.creado_en), m.concepto COLLATE utf8mb4_unicode_ci
  FROM movimientos_caja m
  JOIN usuarios u ON u.id = m.usuario_id
  LEFT JOIN usuarios r ON r.id = m.responsable_id
 WHERE m.estado = 'aprobado';
