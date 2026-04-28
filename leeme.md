# Laboratorio de Docker

Este repositorio contiene la resolución del laboratorio práctico de Docker, cubriendo desde la creación de imágenes hasta el uso de Docker Compose.

---

## 1. Creando imágenes

### Paso 1: Instalación manual en contenedor
Para ejecutar un contenedor basado en `ubuntu` de forma interactiva, abrimos una terminal en VsCode y se escribe:

```bash
docker run -it --name mi-ubuntu ubuntu /bin/bash

** * Donde mi-ubuntu es el nombre que se le da al contenedor. Se puede poner el nombre que se quiera. 

*** Ahora actualizamos la imagen de ubuntu con apt-get update e instalamos curl, con el comando apt-get installa curl -y.

# ¿Con que comando podrías guardar los cambios del contenedor como una imagen nueva? 

Se usa el comando docker commit mi-ubuntu mi-imagen-nueva-con-curl, donde recordemos que mi ubuntu es el nombre del contenedor que tiene ubuntu, y el otro nombre que aparece es el nombre que se le da al contenedor nuevo. 


### Paso 2: Dockerfile
Para automatizar el proceso, hay que crear un fichero llamado Dockerfile:


** * Dockerfile (dentro del fichero se copia el siguiente código)
FROM ubuntu
RUN apt-get update && apt-get install -y curl

** * Ahora en la terminal se ponen los comandos 

docker build -t ubuntu-curl .  (OJO es muy importante el . al final, porque se le indica desde donde debe buscar el fichero en la carpeta)

Ahora se comprueba que funciona correctamente. 

docker run --rm ubuntu-curl curl --version


# ¿Qué comando permite ver las capas de una imagen Docker? 
docker history nombre_imagen
En nuestro ejemplo
docker history ubuntu-curl

# 4. Bind mounts
En este caso, al usar esta tecnología, se le dice al contenedor que use exactamente una carpeta física del
ordenador. Por lo que si se cambia algo en la carpeta física, el contenedor lo ve al instante, sin necesidad de reiniciar.
1. Crear un archivo index.html en la carpeta de trabajo de VisualStudio.
Por ejemplo: 
<h1>Hola, este es mi Bind Mount</h1>
<p>Version 1</p>

2. Montar el contenedor con la ruta a la carpeta de trabajo.
docker run -d --name mi-servidor-web -p 8080:80 -v ${PWD}:/usr/share/nginx/html nginx:latest

3. Abrimos el navegador localhost:8080

Sin cerrar en navegador, cambiar desde VisualStudio el archivo html, por ejemplo Versión 2.
Refrescar la ventana del navegador con F5, se actualiza la página web sola. 

¿que ocurre si se modifica el archivo html? -> Pues que se ve el cambio en el acto.

# 5. Auditando volúmenes (opcional)
El comando es docker volume inspect <nombre_volumen> (en esta tarea ya se ha usado en el apartado de volumenes).


#6. Creando redes privadas
Se crea la red docker network create mi-red.

Se arrancan dos contenedores
docker run -dit --name ubuntu1 --network mi-red ubuntu
docker run -dit --name ubuntu2 --network mi-red ubuntu


Se ejecuta el primer contenedor
docker exec -it ubuntu1 bash
Se instala ping
apt update && apt install -y iputils-ping

Una vez instalado ping, se prueba haciendo un ping al otro contenedor
ping ubuntu2
Se puede ver que el ping funciona correctamente, para pararlo ctrl+c.

* ¿Los contenedores pueden comunicarse entre sí?
Si se pueden comunicar, ya que se ha creado una red LAN entre ellos (virtual).

# 7. Red one (opcional)
¿Para qué serviría ejecutar un contenedor con red none?
El comando none, lo que hace es aislar al contenedor de internet, es como si tuviesemos un ordenador que no
tiene ninguna tarjeta de red, ni siquiera wifi.

Este tipo de contenedores se suelen usar para trabajar con datos sensibles como un contenedor que maneje claves, 
o para comprobar que ocurre con una aplicación si se cae la red.


# 9. Multinetwork (opcional)
Se crean las dos redes
docker network create secure-zone
docker network create public-zone

Se arranca un contenedor en la zona pública
Pregunta 1: ¿Puedes conectarlo también a secure-zone?
Respuesta: ¡Sí, absolutamente! En Docker, un contenedor puede estar conectado a múltiples redes al mismo tiempo. Funciona exactamente igual que si a un ordenador físico le pones dos tarjetas de red distintas (una para el Wi-Fi público y otra con cable directo a un servidor seguro).

Pregunta 2: ¿Qué comando usarías?
Para conectar un contenedor que ya está en funcionamiento a una red nueva, no hace falta borrarlo ni reiniciarlo. Se usa el comando network connect. Ejecuta esto en tu terminal:
docker network connect secure-zone mi-servidor

#9 Docker compose (Compartiendo volumnees)

Paso 1: Crear el archivo
En VSCode, en la misma carpeta donde se hizo index.html (el que se creo en un paso anterior), se crea un archivo nuevo y llámalo así:
docker-compose.yml

Paso 2: Completar el fichero con contenido
Se copia y se pega el siguiente código dentro del fichero docker-compose.yml y guárdalo (Ctrl+S).
(CUIDADO: en los archivos de configuración, los espacios a la izquierda son impartantes, si te equivocas en los espacios, te puede dar errores):

YAML
version: '3.8'

services:
  writer:
    image: alpine
    volumes:
      - mis-logs:/app/logs
    # Escribe la fecha y hora en el archivo cada 30 segundos
    command: sh -c "while true; do date >> /app/logs/registro.txt; sleep 30; done"

  reader:
    image: alpine
    volumes:
      # El ":ro" al final significa Read-Only (Solo lectura)
      - mis-logs:/app/logs:ro
    # Espera 2 segundos a que el writer cree el archivo, y luego lo muestra en pantalla
    command: sh -c "sleep 2 && tail -F /app/logs/registro.txt"

volumes:
  mis-logs:



Paso 3: Comprobando que funciona
Abre la terminal (asegúrate de que estás en la carpeta donde guardaste el archivo) y ejecuta este comando para levantar toda la infraestructura de una vez en segundo plano:

TERMINAL:
docker compose up -d
(Aparecerán mensajes que indican que se estan creandos los elementos....)

Paso 4: Comprobar que funciona
El contenedor writer está escribiendo la fecha en silencio de fondo. Para ver si el contenedor reader lo está leyendo correctamente y mostrándolo, vamos a mirar sus logs (registros). Ejecuta:

TERMINAL:
docker compose logs -f reader
(El -f es para que se quede "escuchando". Deberías ver una fecha en pantalla y, si esperas 30 segundos, aparecerá la siguiente de forma automática). Para salir de esa pantalla de logs, pulsa Ctrl + C.


PERFILES:
Los Profiles (perfiles) en Docker Compose son súper útiles en el mundo real. Imagina que tienes un proyecto enorme: los programadores del backend solo necesitan levantar la base de datos (perfil base), pero los de sistemas necesitan levantar la base de datos más los paneles de administración y monitorización (perfil completo).

Paso 1: Apagar el ejercicio anterior
Se tiene que usar otro archivo docker-compose.yml, por lo que se renombra el primero, y se crea uno nuevo. Luego se apaga y se limpian los contenedores. Ejecuta en la terminal el siguiente comando para limpiar:

TERMINAL:
docker compose down


Paso 2: Se crea el archivo
Se abre o crea otro archivo docker-compose.yml en VS Code.
Si estas usando el mismo fichero de antes, borra todo lo que tiene, y pega este nuevo código.


(Nota: En esta versión se usa la imagen de PostgreSQL de Amazon, ya que la del servidor me da error x509).

YAML
version: '3.8'

services:
  postgres:
    image: public.ecr.aws/docker/library/postgres:latest
    environment:
      POSTGRES_PASSWORD: secreto
    # Este servicio pertenece a AMBOS perfiles
    profiles:
      - base
      - completo

  pgadmin:
    image: dpage/pgadmin4:latest
    environment:
      PGADMIN_DEFAULT_EMAIL: admin@admin.com
      PGADMIN_DEFAULT_PASSWORD: admin
    ports:
      - "5050:80"
    depends_on:
      - postgres
    # Este servicio SOLO pertenece al perfil completo
    profiles:
      - completo
Guarda el archivo (Ctrl+S).



Paso 3: Probando el "Perfil base"
Si se ejecuta Compose pasándole el parámetro --profile base, Docker leerá el archivo y solo levantará los servicios que tengan esa etiqueta. Ejecuta:

TERMINAL:
docker compose --profile base up -d
Si ahora se ejecuta docker ps para ver qué está encendido, verás que solo se ha levantado el contenedor de postgres.

Paso 4: Probando el "Perfil completo"
Para probar el otro perfil, primero apagamos el actual:

Bash
docker compose --profile base down
Y ahora lanzamos el perfil completo:

Bash
docker compose --profile completo up -d
Si haces un docker ps ahora, verás que están encendidos los dos contenedores: tanto postgres como pgadmin.

Paso 5: Comprobar la conexión
Como el ejercicio pedía que pgadmin pudiera conectarse a postgres, vamos a comprobar que funciona:

Abre tu navegador y entra a http://localhost:5050

Inicia sesión con el email admin@admin.com y contraseña admin.

Haz clic en Add New Server (Añadir nuevo servidor).

En la pestaña General, ponle el nombre que quieras (ej. "Mi Base de Datos").

En la pestaña Connection, en el campo Host name/address, escribe el nombre del contenedor: postgres (gracias a la red interna que crea Compose, se encuentran por el nombre, como vimos en el Ejercicio 6).

En Password, escribe secreto y dale a Save.

¡Y ya estarás dentro de tu base de datos desde el panel de control web!



