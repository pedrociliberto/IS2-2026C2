
```
git checkout restapi
git checkout -b ejercicio_2
cp -R plantilla_restapi ejercicio_2
git push -u origin ejercicio_2
```

Commits: https://www.conventionalcommits.org/en/v1.0.0/

Métodos que se sobreescriben en clases heredadas de **AbstractRepository**:
- `load_object`: recibe un hash (fila de base de datos)
- `changeset`: recibe una instancia de la clase (Usuario) y devuelve un hash (email)

En `db/seeds.rb` se pueden definir filas para que se agreguen a las bases de datos una vez iniciada la aplicación (y ejecutada la *migration*).

Migrations: https://sequel.jeremyevans.net/rdoc/files/doc/migration_rdoc.html

Traer del repo [consigna-promos](https://gitlab.com/fiuba-memo2/consigna-promos/) los ***features*** del ejercicio 2, para ir habilitándolos de a uno y hacer TDD.

Features: 
1. Se hace TDD con el ciclo chico (specs y dominio/modelo interno).
2. Se crea una migration para guardar y alterar las nuevas tablas. 
3. Después, creamos el repositorio para la nueva tabla.
4. Finalmente creamos el endpoint nuevo en app.rb, actualizando el sistema para que reciba el nuevo repositorio.
5. Ahí se quita el @wip del feature testeado.

En la carpeta `persistencia/` solo se guardan los repositorios creados.

Si modificamos los objetos del dominio, **debemos actualizar los repositorios para obtener y guardar los datos correctamente**.

Los errores que ocurren en el dominio, deben devolverse al sistema y a los endpoints para **rescatarlos y mostrarlos al usuario final**.

Ejemplo proceso de feature: https://gitlab.com/fiuba-memo2/modelo-de-repositorio/-/commits/ejemplo-cuenta-bancaria/?ref_type=heads

Los tests no pueden depender de datos precargados en la base de datos, ya que puede fallar el pipeline remoto (este arranca con una BDD vacía).
- Se debería destruir el ambiente local para reproducir el error.

```
docker compose stop
docker compose rm
```

### Ejercicio 2

- La promo **Segunda Unidad** no se hace al final.
- Se deben implementar:
	- Promo 2x1
	- Promo Tarjeta
	- Promo Fin de semana
- Agregar también los features `atlas` y `colision_promos`
- `features/support/reset_hook.rb`: después de cada escenario se llama a **/reset**
	- Dentro de ese endpoint **/reset** deberíamos limpiar la base de datos (borrar sus datos, no eliminar las tablas), con los **repositorios** definidos en `persistencia/`
- Necesitamos un endpoint que setea la fecha: **/date**
	- Desde las pruebas debemos poder setear la fecha mock para que la testee
- En el README de `ejercicio_2` poner algo nuevo (quizás la consigna de promos)


- Carritos:
	- Puede haber varios carritos (simulando varios usuarios)
	- Ponemos un identificador de carrito (codigo)
	- Qué carrito estoy pagando
- No hacen falta tests para VALIDAR - solo hay que desarrollar guiado por Test
- Migrations:
	- Si me olvidé hacer un cambio, hago un nuevo archivo, si los otros ya están commiteados (migrados).
	- Usualmente sería mejor relegar la etapa de *migrations* hacia el final del proceso de TDD (empezando por el endpoint, sistema, repositorio y ahí sí migrar).
- No se crean los repositorios dentro del sistema. Se pasan por parámetro.

---

Revisar uso de PROVEEDOR DE FECHA (se llama a algo de mock desde sistema)