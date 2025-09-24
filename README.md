# Laboratorio de Tablas Hash

Una aplicación Flutter educativa para visualizar y entender cómo funcionan las tablas hash, incluyendo funciones hash, manejo de colisiones y rehashing.

## Características

### Funciones Hash
- **Suma ASCII**: Suma los valores ASCII de cada carácter y aplica módulo
- **Pesos Posicionales**: Multiplica cada carácter por su peso posicional (de derecha a izquierda)

### Métodos de Colisión
- **Búsqueda Lineal**: Busca el siguiente slot disponible circularmente
- **Listas Enlazadas**: Mantiene una lista de elementos en cada bucket

### Operaciones
- **Insertar**: Añade nuevos pares clave-valor
- **Buscar**: Encuentra elementos por clave
- **Eliminar**: Remueve elementos (usa tombstones en búsqueda lineal)

### Visualizaciones
- Tabla hash interactiva con buckets animados
- Panel de cálculos que muestra paso a paso el proceso de hash
- Métricas en tiempo real (factor de carga, promedio de pasos, etc.)
- Secuencias de sondeo animadas

## Ejemplos Predefinidos

La aplicación incluye ejemplos que reproducen exactamente los casos de las notas:

### Con Suma ASCII (tabla tamaño 10):
- `omar` → 111 + 109 + 97 + 114 = 431; 431 % 10 = **1**
- `ramo` → 114 + 97 + 109 + 111 = 431; 431 % 10 = **1** (colisión!)
- `arom` → 97 + 114 + 111 + 109 = 427; 427 % 10 = **7**

### Con Pesos Posicionales (tabla tamaño 10):
- `omar` → 444 + 327 + 194 + 114 = 1079; 1079 % 10 = **9**
- `ramo` → 456 + 291 + 218 + 111 = 1076; 1076 % 10 = **6**
- `arom` → 388 + 342 + 222 + 109 = 1061; 1061 % 10 = **1**

## Instalación y Ejecución

1. Asegúrate de tener Flutter instalado
2. Clona o descarga el proyecto
3. Ejecuta `flutter pub get` para instalar dependencias
4. Ejecuta `flutter run` para iniciar la aplicación

## Estructura del Proyecto

```
lib/
├── models/           # Modelos de datos
│   ├── entry.dart
│   ├── bucket.dart
│   ├── hash_table.dart
│   └── hash_calculation.dart
├── services/         # Lógica de negocio
│   ├── hash_service.dart
│   ├── probing_service.dart
│   ├── chaining_service.dart
│   ├── rehash_service.dart
│   └── example_service.dart
├── viewmodels/       # Manejo de estado
│   └── hash_table_view_model.dart
├── views/           # Pantallas
│   └── home_page.dart
└── widgets/         # Componentes UI
    ├── table_view.dart
    ├── bucket_widget.dart
    ├── calculation_panel.dart
    ├── metrics_panel.dart
    ├── control_panel.dart
    ├── animated_table_view.dart
    └── animation_controller.dart
```

## Pruebas

Ejecuta las pruebas unitarias con:
```bash
flutter test
```

Las pruebas cubren:
- Cálculos de hash (ASCII y posicional)
- Búsqueda lineal y manejo de colisiones
- Listas enlazadas y cadenas
- Rehashing y redistribución

## Uso

1. **Configuración**: Ajusta el tamaño de tabla, función hash y método de colisión
2. **Entrada Manual**: Ingresa claves y valores para insertar/buscar/eliminar
3. **Ejemplos**: Usa el botón "Ejemplos" para ver los casos predefinidos
4. **Rehash**: Aumenta el tamaño de tabla cuando el factor de carga sea alto
5. **Métricas**: Observa estadísticas en tiempo real del rendimiento

## Conceptos Educativos

La aplicación enseña:
- Cómo las funciones hash distribuyen elementos
- Qué son las colisiones y cómo manejarlas
- Ventajas y desventajas de diferentes métodos
- Impacto del factor de carga en el rendimiento
- Proceso de rehashing para mantener eficiencia

## Tecnologías

- **Flutter**: Framework de UI
- **Provider**: Manejo de estado
- **Dart**: Lenguaje de programación
- **Material Design**: Sistema de diseño

## Contribuciones

Este proyecto está diseñado para fines educativos. Las mejoras y sugerencias son bienvenidas.