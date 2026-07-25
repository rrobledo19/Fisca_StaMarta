# Fisca_StaMarta — Declaraciones

Sistema de Gestión de Declaraciones Tributarias (Oracle APEX)

## Estructura

```
Declaraciones/
├── ejecutar/          # Scripts batch para despliegue ordenado
├── tablas/            # DDL de tablas, vistas y secuencias
│   └── alters/        # Migraciones y alteraciones
├── procedimientos/    # Paquetes con procedimientos almacenados
├── funciones/         # Paquetes con funciones (pipelined, etc.)
├── pagina/            # Exportaciones de páginas Oracle APEX
│   ├── 150000/        # Aplicación 150000
│   └── 70000/         # Aplicación 70000
└── libreria/          # JavaScript frontend (APEX Dynamic Actions)
```

## Convenciones

- **Esquemas**: `GI_` (Gestión Interna), `DF_` (Datos Fiscales), `SI_` (Sujetos Impuestos), `FI_` (Fiscalización), `SG_` (Seguridad)
- **Idioma**: Español sin abreviaturas extremas
- **Nomenclatura**: `{prefijo}_{nombre_completo}`

## Despliegue

Ejecutar en orden:
1. `ejecutar/tablas.sql`
2. `ejecutar/funciones.sql`
3. `ejecutar/procedimientos.sql`
4. `ejecutar/alters.sql`

## Ramas

- `DEV_FISCA` — Desarrollo activo
- `main` — Producción
