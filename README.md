# Salón de Eventos y Snacks
Hola soy Jose Guadalupe un estudiante de la UG
Este es un sistema web para un salón de eventos con barra de snacks: punto de venta y comandas, cocina y
recepción, renta de salones, renta de brincolines a domicilio, limpieza, cajas por servicio con
cortes y un panel de finanzas para administración.

Se uso
Node.js + Express 5, plantillas EJS con Bootstrap 5.3, MySQL 8, Socket.IO para lo que se actualiza en vivo y Python (ReportLab) para los PDF.
La base de datos y la lógica de negocio corren en contenedores Docker, y la base está en tercera forma normal.

Proyecto de clase dIngeniería en Sistemas Computacionales,
Universidad de Guanajuato 

## Qué necesitas

- **Docker Desktop**. Es lo único para usar el sistema: la base y la app corren en contenedores.
- Solo para programar sin Docker: **Node.js 20** o más nuevo :P y **Python 3** con ReportLab, para los PDF. En Windows, al instalar Python marca *Add python.exe to PATH*.

## Instalar desde cero

```powershell
git clone https://github.com/LupinGno/salon-de-eventos.git
cd salon-de-eventos

copy src\env\.env.example src\env\.env      # y cambia las dos claves secretas del .env si no no funciona
docker compose up -d --build                # levanta MySQL y la app; la primera vez instala toda la base
```

Abre <http://localhost:3000>. La primera vez tarda uno o dos minutos: construye la app e instala la
base. La app no arranca hasta que la base está lista.

| Contenedor | Qué es | Puerto en tu computadora |
| --- | --- | --- |
| `salon_mysql` | Base de datos MySQL 8 | 3307 |
| `salon_app` | Lógica de negocio: Node + Express, con Python para los PDF | 3000 |

`docker compose down` los apaga y `docker compose up -d` los vuelve a prender con todo como estaba.
Si cambias el código, reconstruye la app con `docker compose up -d --build`.

En macOS o Linux, el `copy` es `cp src/env/.env.example src/env/.env`.

Para programar sin reconstruir la imagen, deja solo la base en Docker y corre la app en tu computadora:

```powershell
npm install
pip install -r requirements.txt
docker compose up -d mysql
npm start
```

## Usuarios
| Usuario | Contraseña | Rol |
| --- | --- | --- |
| `admin` | `Admin123` | Administrador |
| `cajero` | `Demo1234` | Cajero de snacks |
| `cocina` | `Demo1234` | Cocina y recepción |
| `salones` | `Demo1234` | Encargado de salones |
| `brincolines` | `Demo1234` | Encargado de brincolines |
| `limpieza` | `Demo1234` | Limpieza |
| `cliente` | `Demo1234` | Cliente  |

## Base de datos en tercera forma normal

47 tablas en MySQL 8, todas instaladas por `base_de_datos/instalar_todo.sql`.

## Si algo falla

| Síntoma | Causa y arreglo |
| --- | --- |
| `TypeError: argument handler must be a function` al arrancar | Archivos copiados a medias: el `router.js` es más nuevo que algún controlador. Busca el nombre que pide esa línea en el controlador; si no está, vuelve a copiar ese archivo. |
| Cambié el código y la app en Docker sigue igual | Reconstrúyela: `docker compose up -d --build`. |
| La app de Docker no arranca | Revisa su registro con `docker compose logs app` y que exista `src/env/.env`. |
| `no configuration file provided` | No estás en la carpeta del proyecto: entra a la que tiene `docker-compose.yml`. |
| El puerto 3000 está ocupado | Tienes `npm start` corriendo: deténlo, o apaga la app con `docker compose stop app`. |
| Las gráficas salen en blanco, sin ejes | Falta Chart.js: corre `npm install` y recarga con Ctrl+F5. |
| No salen los PDF | Falta Python o ReportLab: `pip install -r requirements.txt`. |
| `docker compose up` dice que `salon_mysql` ya existe | Ya tenías un contenedor con ese nombre: bórralo con `docker rm -f salon_mysql` o sigue usando el tuyo. |
| No conecta a la base | Revisa que `DB_PORT` del `.env` sea `3307` y que el contenedor esté corriendo (`docker ps`). |

## Carpetas

```
src/
  app.js              arranque del servidor
  routes/             rutas, permisos por rol y módulos
  controllers/        lógica de negocio (*Service.js) y controladores; *_pdf.py genera los PDF
  views/              pantallas EJS por módulo
  public/             estilos, scripts del navegador y fotos subidas
  database/           conexión y revisión de la base
Dockerfile            imagen de la app (Node + Python para los PDF)
docker-compose.yml    los dos contenedores: base de datos y app
base_de_datos/
  instalar_todo.sql   toda la base en un paso (la usa docker-compose)
```
