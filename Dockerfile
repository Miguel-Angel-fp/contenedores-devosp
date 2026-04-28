#Ejercicio 1. Construyendo el Dockerfile
#Se comentan las dos siguientes líneas para realizar la parte opcional 2
#FROM ubuntu
#RUN apt-get update && apt-get install -y curl




## 2. Limpiando imágenes (Opcional)

Hay que crear un `Dockerfile` y se tiene que modificar en tres pasos y ejecutar. Los tres pasos:
1. Solo `FROM ubuntu`.
2. Añadiendo `curl`.
3. Añadiendo `wget`.

En cada paso he hay que construir la imagen usando el mismo nombre: `docker build -t limpiando-ubuntu .`

**Pregunta:** ¿Qué ocurre con las imágenes anteriores?
**Respuesta:** Al listar las imágenes con `docker images`, se puede ver que hay imágenes que no tienen nombre
Eso es porque hemos usado el mismo nombre para el build de los tres pasos.
Al ejecutar el comando docker images, no aparece imágenes sin nombre, que significa que esas imágenes
son HUERFANAS porque la nueva versión les ha "robado" la etiqueta.
Se pueden borrar usando el comando `docker image prune`.

## 3. Volúmenes persistentes
1. Hay que descargar postgre en un contenedor. 
docker run -d --name mi-postgres -v pg-data:/var/lib/postgresql/data -e POSTGRES_PASSWORD=secreto postgres

NOTA. Si la descarga de postgree da error, Se puede probar la descarga desde los servidores de AWS.
docker pull public.ecr.aws/docker/library/postgres:latest

2. Arrancamos el SGBD postgree (desde AWS).
docker run -d --name mi-postgres -v pg-data:/var/lib/postgresql/data -e POSTGRES_PASSWORD=secreto public.ecr.aws/docker/library/postgres:latest


DA ERROR: Indica que se debe montar la BD en otra ruta que no sea /data. 
En una carpeta más arriba /var/lib/postgresql. 
El error se ha producido porque se ha descargado la versión 18 de postgre. 

Se debe usar el comando para montar en otra ruta.
    docker run -d --name mi-postgres -v pg-data:/var/lib/postgresql -e POSTGRES_PASSWORD=secreto public.ecr.aws/docker/library/postgres:latest


3. Entramos en la BD.
docker exec -it mi-postgres psql -U postgres

    Ejecuto los comandos para crear la tabla e insertar la fila.
    INSERT INTO items(name) VALUES ('item1');
    INSERT INTO items(name) VALUES ('item1');
    SELECT * FROM items;  Aqui vemos que el registro está insertado. 
    Salimos de la terminal de la BD.


4. Se borra el contenedor
docker rm -f mi-postgres    
5. Se crea un nuevo contenedor
docker run -d --name mi-nuevo-postgres -v pg-data:/var/lib/postgresql -e POSTGRES_PASSWORD=secreto public.ecr.aws/docker/library/postgres:latest
6. Se entra a la BD.
docker exec -it mi-nuevo-postgres psql -U postgres
7. Se ve si están los datos.
SELECT * FROM items


VOLUMEN: Es un espacio real del disco duro. Es como si creas una carpeta en el ordenador dentro de WSL y dentro guardas las cosas.
Con este comando se puede consultar el volumen.
docker volume inspect pg-data
