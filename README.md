
1.1 Estructura:
La base de datos contiene las siguientes tablas:
paciente, profesional_sanitario, especialidad, cita, historial_clinico, ingreso, planta y  habitacio. Algunas de estas tablas estan relacionadas entre ellas, asi se evita almacenar repetidamente la misma informacionç

1.2 

Se ha creado un schema llamado hospital y todas las tablas, DOMAIN, índices y la vista se han creado dentro

1.3 
He creado los siguientes DOMAIN:
dominio_dni
dominio_telefono
dominio_sexo
dominio_estado_cita
dominio_estado_ingreso



1.4 

Para garantizar la integridad y consistencia de los datos se han utilizado diferentes restricciones:

PRIMARY KEY: identifica de forma única cada registro.
FOREIGN KEY: establece las relaciones entre las diferentes tablas.
NOT NULL: obliga a introducir valores en los campos necesarios.
UNIQUE: evita la duplicación de determinados datos, como el DNI.
CHECK: limita los valores que pueden almacenarse.
DEFAULT: asigna valores automáticamente cuando no se proporciona uno.

También se han utilizado las opciones ON DELETE RESTRICT y ON DELETE CASCADE para controlar el comportamiento de los registros relacionados cuando se elimina un dato.

1.5 Índices

He creado índices para mejorar el rendimiento de las consultas más habituales:
idx_cita_paciente
idx_cita_profesional
idx_cita_fecha
idx_ingreso_paciente
idx_ingreso_habitacion
idx_ingreso_estado



1.6 

He creado la vista hospital.vw_pacientes_ingresados. Permite consultar los pacientes que actualmente tienen un ingreso activo.

Muestra:

Identificador del ingreso.
Identificador del paciente.
DNI.
Nombre y apellidos.
Fecha de ingreso.
Planta.
Habitación.
Motivo del ingreso.
Estado del ingreso.



1.7 Decisiones de diseño

Se han separado las entidades en diferentes tablas para reducir la duplicación de información y facilitar el mantenimiento de los datos.

La tabla especialidad permite evitar repetir el nombre de una especialidad para cada profesional sanitario.

Las tablas planta y habitacion permiten representar la ubicación física de los pacientes ingresados de forma estructurada.

La tabla ingreso permite registrar los ingresos hospitalarios y relacionarlos con un paciente y una habitación.

La tabla historial_clinico tiene una relación con paciente, permitiendo almacenar la información clínica asociada a cada paciente.

Las relaciones entre las tablas se han establecido mediante claves primarias y claves foráneas, garantizando la integridad referencial.

1.  

La primera modificación añade el campo fecha_alta_registro a la tabla paciente, utilizando CURRENT_DATE como valor por defecto.

La segunda modificación añade el campo observaciones a la tabla ingreso para permitir almacenar información adicional sobre el ingreso hospitalario.

Estas modificaciones demuestran la posibilidad de modificar la estructura de las tablas una vez creadas.


EJERCICIO 2: He realizado las consultas utilizando diferentes recursos de SQL

3.3: Creo columna prioridad. Actualizo a Alta a los pacientes que tienen mas de 5visitas pendientes

4.4

El error del trigger es que resta una cama disponible cada vez que se inserta un ingreso, pero nunca comprueba si la habitación tiene camas disponibles. Por tanto, camas_disponibles podría llegar a valores negativos.

4.5

En producción, este error podría provocar sobreocupación de habitaciones, asignación de pacientes a habitaciones sin camas disponibles y datos incorrectos sobre la disponibilidad de camas.

4.7
La solución comprueba que camas_disponibles sea mayor que cero antes de reducir su valor. Si no hay camas disponibles, se lanza una excepción y el ingreso no se completa correctamente. Asi se evita que el número de camas disponibles sea negativo


5.1

Las dos opciones pueden ser útiles, pero depende de lo que queramos hacer. Los `JOIN` suelen funcionar mejor cuando necesitamos juntar información de varias tablas. Las subconsultas también pueden funcionar bien, pero si son muy complejas o se ejecutan muchas veces pueden ser menos eficientes.

5.2

Los JOIN suelen ser más fáciles de mantener cuando trabajamos con varias tablas, porque se ve claramente cómo están relacionadas. Las subconsultas pueden ser más difíciles de modificar si están muy anidadas o son complicadas. Aun así, una subconsulta sencilla puede ser una buena opción para resolver una condición concreta.

5.3

Depende del caso. Los JOIN suelen ser más fáciles de leer cuando queremos combinar datos de varias tablas. En cambio, las subconsultas pueden ser más claras cuando queremos comprobar algo concreto, por ejemplo si existe o no un registro usando EXISTS o NOT EXISTS.

5.4

Un JOIN es más adecuado cuando:

- Necesitamos información de varias tablas.
- Queremos relacionar registros mediante sus claves.
- Tenemos que combinar varias tablas.
- Necesitamos mostrar datos de diferentes tablas en el resultado.

5.5

Una subconsulta puede ser mejor opción cuando:

- Queremos comprobar si existe un registro con `EXISTS`.
- Queremos comprobar que no existe un registro con `NOT EXISTS`.
- Queremos comparar un dato con el resultado de otra consulta.
- Necesitamos utilizar resultados como `COUNT`, `AVG` o `MAX` dentro de otra consulta.

