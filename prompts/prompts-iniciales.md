# Prompt 1:

Tarea: Hay que actualizar la base de datos segun el mermaid que voy a adjuntar. Debes analizar nuestro modelo actual de base de datos y comparar con el diagrama mermaid. Luego generar las migraciones correctas para que nuestra base de datos refleje lo del diagrama mermaid.

Rol: Eres un senior database engineer

Notas:

- Los cambios realizados en la bd y las migraciones hay que registrarlos en backend/prisma

Diagrama:
erDiagram
COMPANY {
int id PK
string name
}
EMPLOYEE {
int id PK
int company_id FK
string name
string email
string role
boolean is_active
}
POSITION {
int id PK
int company_id FK
int interview_flow_id FK
string title
text description
string status
boolean is_visible
string location
text job_description
text requirements
text responsibilities
numeric salary_min
numeric salary_max
string employment_type
text benefits
text company_description
date application_deadline
string contact_info
}
INTERVIEW_FLOW {
int id PK
string description
}
INTERVIEW_STEP {
int id PK
int interview_flow_id FK
int interview_type_id FK
string name
int order_index
}
INTERVIEW_TYPE {
int id PK
string name
text description
}
CANDIDATE {
int id PK
string firstName
string lastName
string email
string phone
string address
}
APPLICATION {
int id PK
int position_id FK
int candidate_id FK
date application_date
string status
text notes
}
INTERVIEW {
int id PK
int application_id FK
int interview_step_id FK
int employee_id FK
date interview_date
string result
int score
text notes
}

       COMPANY ||--o{ EMPLOYEE : employs
       COMPANY ||--o{ POSITION : offers
       POSITION ||--|| INTERVIEW_FLOW : assigns
       INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
       INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
       POSITION ||--o{ APPLICATION : receives
       CANDIDATE ||--o{ APPLICATION : submits
       APPLICATION ||--o{ INTERVIEW : has
       INTERVIEW ||--|| INTERVIEW_STEP : consists_of
       EMPLOYEE ||--o{ INTERVIEW : conducts

# Respuesta 1:

He creado el plan de migración. Antes de proceder, tengo algunas preguntas importantes para asegurarme de que el plan se alinea con tus expectativas:
Resumen del Plan
El esquema actual tiene 4 modelos centrados en Candidate (Candidate, Education, WorkExperience, Resume). El diagrama Mermaid define 9 modelos para un sistema ATS completo.
Preguntas de Clarificación:
Eliminación de modelos existentes: Los modelos Education, WorkExperience y Resume actuales no aparecen en el diagrama Mermaid. ¿Confirmas que deseas eliminarlos? Esto eliminará cualquier dato existente en esas tablas.
Datos existentes: ¿La base de datos tiene datos de producción que necesiten preservarse, o es un ambiente de desarrollo donde podemos hacer la migración destructiva sin preocupaciones?
Campos opcionales: En el diagrama Mermaid, algunos campos como employee_id en Interview y varios campos en Position no especifican si son requeridos u opcionales. He asumido:
employee_id en Interview: opcional (el entrevistador puede asignarse después)
Campos descriptivos en Position (description, location, requirements, etc.): opcionales
¿Es correcto este enfoque?
Nombre de la migración: Planeo nombrar la migración initial_ats_schema. ¿Prefieres otro nombre?

# Prompt 2:

Analiza las tablas que tenemos y aplica indices si es necesario

# Resultado 2:

## Resumen de Índices Aplicados

| Tabla              | Índice                           | Propósito                                  |
| ------------------ | -------------------------------- | ------------------------------------------ |
| **Employee**       | `company_id`                     | Listar empleados por empresa               |
| **Employee**       | `email`                          | Búsqueda por email                         |
| **Position**       | `company_id`                     | Listar posiciones por empresa              |
| **Position**       | `status, is_visible`             | Filtrar posiciones activas/visibles        |
| **Position**       | `application_deadline`           | Filtrar por fecha límite                   |
| **InterviewStep**  | `interview_flow_id, order_index` | Ordenar pasos de entrevista                |
| **Application**    | `position_id, status`            | Filtrar aplicaciones por posición y estado |
| **Application**    | `candidate_id`                   | Historial del candidato                    |
| **Application**    | `application_date`               | Filtrar por fecha                          |
| **Interview**      | `application_id`                 | Entrevistas por aplicación                 |
| **Interview**      | `employee_id`                    | Agenda del entrevistador                   |
| **Interview**      | `interview_date`                 | Filtrar/ordenar por fecha                  |
| **Education**      | `candidateId`                    | FK lookup                                  |
| **WorkExperience** | `candidateId`                    | FK lookup                                  |
| **Resume**         | `candidateId`                    | FK lookup                                  |

**Total: 15 índices** optimizando las consultas más comunes en un sistema ATS.

# Prompt 3:

Ahora realiza un analisis de las tablas para verificar si estan bien normalizadas. Solo hay que realizar la normalizacion a tablas que sea 100% necesarias.

# Resultado 3:

### Normalización 3FN Aplicada

| Antes                         | Después               |
| ----------------------------- | --------------------- |
| `Position.companyDescription` | `Company.description` |

### Migración Generada

```sql
-- AlterTable
ALTER TABLE "Company" ADD COLUMN "description" TEXT;

-- AlterTable
ALTER TABLE "Position" DROP COLUMN "company_description";
```
