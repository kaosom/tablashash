# Tablas Hash - Implementación Educativa

Esta aplicación Flutter demuestra los diferentes métodos de resolución de colisiones en tablas hash, implementando las cuatro soluciones principales para manejar colisiones de manera eficiente.

## 🎯 Objetivo

Mostrar de manera visual e interactiva cómo funcionan las diferentes técnicas de resolución de colisiones en tablas hash, permitiendo a los usuarios experimentar con diferentes métodos y ver el impacto en el rendimiento.

## 📚 Métodos Implementados

### 1. Búsqueda Lineal (Linear Probing)
**Descripción**: "Busca la siguiente casilla libre"

**Funcionamiento**:
- Si el índice calculado está ocupado, prueba el siguiente (índice+1)
- Continúa secuencialmente hasta encontrar un lugar libre
- Si llega al final, da la vuelta al inicio (operación circular)

**Ejemplo**:
```
Tabla con 10 posiciones (0-9)
Hash("Omar") → índice 1 → se guarda en posición 1
Hash("Ramo") → también índice 1 → colisión → prueba posición 2 → libre → se guarda en 2
Hash("Roma") → también índice 1 → prueba 2 (ocupado) → prueba 3 (libre) → se guarda en 3
```

**Búsqueda**:
- Para encontrar "Ramo": calcula índice (1) → si no está en 1, mira 2, luego 3, etc.
- Continúa hasta encontrar el elemento o topar con un cajón vacío

**Eliminación**:
- Usa "tumbas" (tombstones) para marcar elementos eliminados
- Las tumbas permiten que las búsquedas continúen correctamente

**Ventajas**:
- ✅ Muy simple, usa solo un arreglo
- ✅ Acceso directo a memoria contigua

**Desventajas**:
- ❌ Formación de "bloques" (clustering) con muchas colisiones
- ❌ Recorridos largos en el peor caso

### 2. Encadenamiento (Separate Chaining)
**Descripción**: "Listas en cada cajón"

**Funcionamiento**:
- Cada cajón contiene una lista de elementos
- Si varias claves caen en el mismo índice, se encadenan en la lista
- **No hay rehashing automático**: Las cadenas pueden crecer sin límite

**Ejemplo**:
```
Hash("Omar") → índice 1 → caja 1: [("Omar", "5529...")]
Hash("Ramo") → índice 1 → caja 1: [("Omar", "..."), ("Ramo", "4400...")]
Hash("Roma") → índice 1 → caja 1: [("Omar", "..."), ("Ramo", "..."), ("Roma", "...")]
```

**Búsqueda**:
- Va al cajón calculado y recorre su lista hasta encontrar la clave

**Eliminación**:
- Muy fácil: quita el nodo de la lista sin afectar otros cajones

**Ventajas**:
- ✅ Inserción/eliminación sencillos
- ✅ No "rompe" las búsquedas de otros elementos
- ✅ Escala mejor con muchos datos
- ✅ No requiere rehashing automático

**Desventajas**:
- ❌ Usa estructuras adicionales (listas)
- ❌ Si la función hash es mala, una lista puede crecer mucho

### 3. Función Hash Mejorada (Position Weighted)
**Descripción**: "Hacer la función hash más discriminante"

**Funcionamiento**:
- Multiplica el código ASCII de cada carácter por su posición
- Suma los valores ponderados para obtener mejor dispersión

**Ejemplo**:
```
"omar": 111×1 + 109×2 + 97×3 + 114×4 = 111 + 218 + 291 + 456 = 1,076 → 1,076 mod 10 = 6
"ramo": 114×1 + 97×2 + 109×3 + 111×4 = 114 + 194 + 327 + 444 = 1,079 → 1,079 mod 10 = 9
```

**Ventajas**:
- ✅ Reduce colisiones para anagramas y palabras similares
- ✅ No requiere cambiar el tamaño de la tabla

**Desventajas**:
- ❌ Cambiar la función implica recolocar elementos existentes
- ❌ Si la función sigue siendo mala, aún habrá colisiones

### 4. Rehashing (Aumentar Tamaño)
**Descripción**: "Pesos posicionales + Búsqueda lineal + Rehashing automático"

**Funcionamiento**:
- **Combina Solución 3 + Búsqueda lineal + Rehashing automático**
- Usa función hash mejorada (pesos posicionales) para mejor dispersión
- Usa búsqueda lineal para resolver colisiones
- **No se activa por colisiones individuales**
- Se activa solo cuando el **factor de carga** supera un umbral (ej: 70%)
- Aumenta el número de cajones (ej: de 10 a 15)
- Recalcula el índice de todos los elementos con el nuevo tamaño
- Redistribuye los elementos en la tabla más grande

**Ejemplo**:
```
Antes: 10 cajones, 7 ocupados → factor de carga 70% → REHASH
Después: 15 cajones → mod 15 → recalculas índices de todas las claves
Resultado: "Omar", "Ramo" y "Arom" pueden terminar en índices diferentes
```

**Proceso**:
1. Usar función hash mejorada (pesos posicionales)
2. Si hay colisión, usar búsqueda lineal
3. Verificar factor de carga (elementos/tamaño)
4. Si supera umbral (70%), crear tabla nueva más grande
5. Tomar cada (clave, valor) de la tabla vieja
6. Aplicar función hash con nuevo tamaño
7. Insertar en nuevo índice usando búsqueda lineal
8. Descartar tabla vieja

**Ventajas**:
- ✅ Mejor dispersión con pesos posicionales
- ✅ Reduce colisiones de golpe al bajar la densidad
- ✅ Solo se activa cuando es necesario
- ✅ No usa sublistas/encadenamiento

**Desventajas**:
- ❌ Costo puntual por rehashing (mover todo)
- ❌ Requiere más memoria
- ❌ Las colisiones pueden seguir ocurriendo (es normal)

## 🏗️ Arquitectura del Código

### Modelos (`lib/models/`)

#### `HashTable`
- Contiene la tabla hash principal
- Gestiona buckets, función hash y método de colisión
- Calcula factor de carga y determina cuándo hacer rehashing

#### `HashMethod`
- Enum que define los 4 métodos disponibles
- Proporciona nombres descriptivos y configuraciones

#### `HashCalculation`
- Almacena el resultado de un cálculo de hash
- Incluye valores ASCII, suma, índice y función utilizada

#### `OperationDetails`
- Almacena información detallada de cada operación
- Incluye pasos de colisión, acciones y resultados
- Base para `ProbingDetails`, `ChainingDetails` y `RehashDetails`

#### `CollisionStep`
- Representa un paso individual en la resolución de colisiones
- Incluye acción, descripción, índice y elementos existentes

#### `Bucket`
- Representa un cajón en la tabla hash
- Contiene lista de entradas (para chaining) o una entrada (para probing)

#### `Entry`
- Representa un elemento en la tabla hash
- Incluye clave, valor y flag de tumba para eliminaciones

### Servicios (`lib/services/`)

#### `HashService`
- Calcula hashes usando suma ASCII o pesos posicionales
- Proporciona explicaciones detalladas de los cálculos

#### `ProbingService`
- Implementa búsqueda lineal
- Maneja inserción, búsqueda y eliminación con sondeo
- Gestiona tumbas para eliminaciones
- Proporciona información detallada de colisiones y pasos

#### `ChainingService`
- Implementa encadenamiento separado
- Maneja listas en cada cajón
- Proporciona información de recorrido y colisiones
- Detalla cada paso en la cadena

#### `RehashService`
- Implementa rehashing automático
- Redistribuye elementos en tabla más grande
- Mantiene historial de pasos del proceso

#### `ExampleService`
- Proporciona ejemplos predefinidos
- Genera datos aleatorios para pruebas
- Incluye explicaciones de cálculos

## 🎮 Funcionalidades de la Aplicación

### Operaciones Disponibles
- **Insertar**: Agregar nuevo elemento a la tabla
- **Buscar**: Encontrar elemento existente
- **Eliminar**: Quitar elemento de la tabla

### Métodos de Resolución
- **Solución 1**: Suma ASCII + Búsqueda Lineal
- **Solución 2**: Suma ASCII + Listas Enlazadas
- **Solución 3**: Pesos Posicionales + Búsqueda Lineal
- **Solución 4**: Pesos Posicionales + Búsqueda Lineal + Rehashing Automático

### Características Interactivas
- **Animaciones**: Visualización paso a paso de operaciones
- **Proceso Detallado**: Información completa de colisiones y resolución
- **Métricas**: Estadísticas de rendimiento en tiempo real
- **Ejemplos**: Datos predefinidos para demostración
- **Rehashing**: Aumento automático de tamaño de tabla
- **Límites**: Campos de entrada limitados a 10 caracteres

## 🚀 Cómo Usar

1. **Seleccionar Método**: Elige una de las 4 soluciones disponibles
2. **Configurar Tabla**: Ajusta el tamaño inicial (5-50 posiciones)
3. **Ingresar Datos**: Usa los campos de clave y valor (máx. 10 caracteres)
4. **Ejecutar Operación**: Inserta, busca o elimina elementos
5. **Observar Resultados**: Ve las animaciones y métricas en tiempo real
6. **Experimentar**: Prueba diferentes combinaciones y observa el comportamiento

## 📊 Métricas y Análisis

La aplicación proporciona métricas en tiempo real:
- **Factor de Carga**: Porcentaje de ocupación de la tabla
- **Colisiones**: Número de colisiones por operación
- **Pasos de Búsqueda**: Número de posiciones visitadas
- **Longitud Máxima de Cadena**: Para métodos de encadenamiento
- **Proceso Detallado**: Información paso a paso de cada operación

### Proceso Detallado de Colisiones

Para cada operación, la aplicación muestra:
- **Cálculo de Hash**: Valores ASCII, suma y módulo
- **Secuencia de Colisiones**: Cada paso del proceso de resolución
- **Acciones Específicas**: INSERTAR, COLISIÓN, REUTILIZAR, etc.
- **Elementos Existentes**: Qué se encontró en cada posición
- **Resultado Final**: Éxito o error con número de pasos

## 🎯 Casos de Uso Educativos

### Escenario 1: Anagramas
- **Problema**: "omar", "ramo", "arom" chocan con suma ASCII simple
- **Solución**: Usar pesos posicionales para dispersar mejor

### Escenario 2: Tabla Pequeña
- **Problema**: Muchas colisiones por falta de espacio
- **Solución**: Rehashing para aumentar tamaño

### Escenario 3: Eliminaciones Frecuentes
- **Problema**: En búsqueda lineal, eliminar mal rompe búsquedas
- **Solución**: Usar encadenamiento o tumbas

### Escenario 4: Acceso Rápido
- **Problema**: Quieres evitar punteros/listas
- **Solución**: Búsqueda lineal con control de carga

### Escenario 5: Rehashing Correcto
- **Problema**: ¿Por qué siguen colisionando después del rehashing?
- **Explicación**: Es normal que sigan colisionando. El rehashing reduce la densidad, no elimina todas las colisiones
- **Ejemplo**: Después de rehashing, "angel" y "mora" pueden seguir colisionando en el índice 14
- **Solución**: Usar encadenamiento para manejar las colisiones restantes

## 🔧 Configuración Técnica

### Requisitos
- Flutter 3.0+
- Dart 3.0+

### Dependencias
- `flutter/material.dart`: UI components
- `flutter/services.dart`: Input formatters

### Estructura de Archivos
```
lib/
├── models/          # Modelos de datos
├── services/        # Lógica de negocio
├── widgets/         # Componentes UI
├── views/           # Pantallas
├── viewmodels/      # Lógica de presentación
└── theme/           # Configuración de tema
```

## 📝 Notas de Implementación

- **Tumbas**: Se usan para marcar elementos eliminados en búsqueda lineal
- **Rehashing Automático**: Se activa solo para búsqueda lineal cuando hay muchas colisiones
- **Chaining Puro**: No tiene rehashing automático, las cadenas pueden crecer sin límite
- **Solución 4**: Solo se aplica a "Pesos Posicionales + Listas Enlazadas" (rehashing manual)
- **Límites de Entrada**: Claves y valores limitados a 10 caracteres
- **Animaciones**: Visualización paso a paso de todas las operaciones
- **Métricas**: Cálculo en tiempo real de rendimiento
- **Proceso Detallado**: Información completa de colisiones y resolución
- **Código Limpio**: Sin comentarios, implementación de calidad profesional

## 🎓 Valor Educativo

Esta implementación permite a los estudiantes:
- Ver visualmente cómo funcionan las tablas hash
- Comparar diferentes métodos de resolución de colisiones
- Entender el impacto del factor de carga en el rendimiento
- Experimentar con diferentes funciones hash
- Observar el proceso de rehashing en tiempo real

La aplicación combina teoría y práctica, proporcionando una herramienta interactiva para el aprendizaje de estructuras de datos avanzadas.