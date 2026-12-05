# Salón de Eventos y Snacks
Hola soy Jose Guadalupe un estudiante de la UG
Este es un sistema web para un salón de eventos con barra de snacks: punto de venta y comandas, cocina y
recepción, renta de salones, renta de brincolines a domicilio, limpieza, cajas por servicio con
cortes y un panel de finanzas para administración.

Se uso
Node.js + Express 5, plantillas EJS con Bootstrap 5.3, MySQL 8, Socket.IO para lo que se actualiza en vivo y Python (ReportLab) para los PDF.

Proyecto de clase dIngeniería en Sistemas Computacionales,
Universidad de Guanajuato 

## Qué necesitas

- **Node.js 20** o más nuevo :P
- **Docker Desktop** (para MySQL)
- **Python 3** con ReportLab, para los PDF. En Windows, al instalar Python marca *Add python.exe to PATH*.

## Instalar desde cero

```powershell
git clone https://github.com/LupinGno/salon-de-eventos.git
cd salon-de-eventos

npm install
pip install -r requirements.txt

copy src\env\.env.example src\env\.env      # y cambia las dos claves secretas del .env si no no funciona
docker compose up -d                        # levanta MySQL y la primera vez instala toda la base

npm start
```

Abre <http://localhost:3000>. La primera vez MySQL tarda unos 30 segundos en instalar la base; si
la app dice que no se pudo conectar, espera y vuelve a cargar.

En macOS o Linux, el `copy` es `cp src/env/.env.example src/env/.env`.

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


Deja listo para hacer en vivo:

| Qué | Dónde | Qué pasa |
| --- | --- | --- |
| Evento de salón de hoy, ya liquidado | Renta de salones → la reserva de hoy | Entregar, recibir, y Limpieza lo marca limpio: se devuelve la cuota |
| Brincolín recogido esperando revisión | Limpieza → Castillo Arcoíris | "Limpio y sin daños" devuelve la garantía por el mismo medio |
| Brincolín en reparación | Renta de brincolines → Equipo → Tobogán Tropical | "Regresó de reparación" pide cuánto costó |
| Reserva con el pago vencido | Renta de salones → la de mañana | Cancelar: solo regresa la cuota, lo abonado se queda |
| Cancelación de comida y un vale pendientes | Cajas → Aprobaciones | El administrador los aprueba |
| Comandas de hoy sin terminar | Cocina y recepción | Una pendiente, una preparándose y una lista |

## Pruebas

Con el servidor corriendo y la base **recién instalada**:

```powershell
cd pruebas
npm install
npm test
```

Son 146 pruebas de aceptación que entran a la app como cada rol y revisan la base de datos.


## Si algo falla

| Síntoma | Causa y arreglo |
| --- | --- |
| `TypeError: argument handler must be a function` al arrancar | Archivos copiados a medias: el `router.js` es más nuevo que algún controlador. Busca el nombre que pide esa línea en el controlador; si no está, vuelve a copiar ese archivo. |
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
  database/           conexión y revisión de migraciones
base_de_datos/
  instalar_todo.sql   toda la base en un paso (la usa docker-compose)
  demo_presentacion.sql
  migraciones/        para actualizar una base existente
pruebas/              pruebas de aceptación
```
