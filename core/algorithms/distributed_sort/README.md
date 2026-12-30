# Distributed Sort — Common Lisp

Implementación de la especificación [09_Distributed_Sort](https://yorche3.github.io/programming_languages/core/algorithms/09_Distributed_Sort/) en **Common Lisp**, ejecutado con **Roswell (ros)** sobre **SBCL** y probado con **FiveAM**.

Implementa cuatro operaciones sobre vectores de enteros no negativos —**counting-sort**, **radix-sort** (LSD decimal), **bucket-sort** y **shell-sort** (brechas por mitades)— con un ordenamiento por inserción propio para las cubetas y sin delegar en `sort` de la biblioteca.

Implementation of the [09_Distributed_Sort](https://yorche3.github.io/programming_languages/core/algorithms/09_Distributed_Sort/) specification in **Common Lisp**, run with **Roswell (ros)** on **SBCL** and tested with **FiveAM**.

It implements four operations over vectors of non-negative integers —**counting-sort**, **radix-sort** (decimal LSD), **bucket-sort** and **shell-sort** (halving gaps)— with an own insertion sort for the buckets and without delegating to the library `sort`.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| `distributed-sort.asd` | Sistemas ASDF `distributed-sort` y `distributed-sort/tests` / ASDF systems `distributed-sort` and `distributed-sort/tests` |
| `src/distributed-sort.lisp` | Paquete, cuatro operaciones exportadas y helpers internos (`maximum`, `insertion-sort`, `counting-sort-by-digit`) / Package, four exported operations and internal helpers |
| `tests/distributed-sort-test.lisp` | Suite FiveAM con los casos de la especificación / FiveAM suite with the specification cases |
| `run-tests.lisp` | Cargador y ejecutor; sale con código `1` si hay fallos / Loader and runner; exits with `1` on failure |
| `README.markdown`, `README.org` | Archivos sin contenido ya presentes en el módulo; no se modifican en este paso / Contentless files already in the module; not modified in this step |
| `.gitignore` | Archivos compilados excluidos (`*.fasl`, etc.) / Ignored compiled files (`*.fasl`, etc.) |

**Desviación respecto a «Ubicación esperada» / Deviation from «Expected Location»:** la especificación propone `test/` con `distributed_sort_test.ext` y `run_tests.ext`. El módulo usa `tests/` (plural), `run-tests.lisp` en la raíz y nombres en kebab-case. Motivo: es la convención ASDF/FiveAM que siguen las bases homologadas del mismo lenguaje (`data_structures_basics`), y el nombre idiomático de Common Lisp es `distributed-sort`, no `distributed_sort`. / The specification proposes `test/` with `distributed_sort_test.ext` and `run_tests.ext`. The module uses `tests/` (plural), `run-tests.lisp` at the root, and kebab-case names. Reason: it is the ASDF/FiveAM convention followed by the homologated same-language base (`data_structures_basics`), and the idiomatic Common Lisp name is `distributed-sort`.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** Los archivos se escribieron a mano, sin plantilla generada. La compilación y la gestión de sistemas se hacen con **ASDF** y las pruebas con **FiveAM**, ambos cargados desde el entorno de Roswell. El algoritmo se implementa directamente sobre vectores con `aref`, `vector-push-extend` y bucles `loop`/`do`/`dotimes`.

**EN:** The files were written by hand, not from a generated template. Compilation and system management use **ASDF**, and tests use **FiveAM**, both loaded from the Roswell environment. The algorithms work directly on vectors with `aref`, `vector-push-extend` and `loop`/`do`/`dotimes` loops.

---

## 📄 Configuración clave / Key Configuration

**ES:** `distributed-sort.asd` declara el sistema principal sin dependencias externas y el sistema `distributed-sort/tests`, que depende de `fiveam` y ejecuta `run-tests` en `test-op`. Ese `test-op` no propaga el fallo al proceso (ver _Limitaciones_); el código de salida lo fija `run-tests.lisp`.

**EN:** `distributed-sort.asd` declares the main system with no external dependencies and the `distributed-sort/tests` system, which depends on `fiveam` and calls `run-tests` from `test-op`. That `test-op` does not propagate the failure to the process (see _Known limitations_); the exit code is set by `run-tests.lisp`.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
# Compilación con recompilación forzada / Forced compilation
ros run --eval '(asdf:load-asd (truename "distributed-sort.asd"))' \
        --eval '(asdf:compile-system :distributed-sort :force t)' \
        --eval '(asdf:compile-system :distributed-sort/tests :force t)' \
        --eval '(uiop:quit)'

# Ejecución de pruebas / Run tests
ros run --load run-tests.lisp --eval '(uiop:quit)'
```

**Salida real / Actual output** (compilación, con la ruta personal abreviada a `~`):

```text
; compiling file "~/programming_languages/common-lisp/core/algorithms/distributed_sort/src/distributed-sort.lisp" (written 30 DEC 2026 05:30:18 PM):

; wrote ~/.cache/common-lisp/sbcl-2.6.5.roswell-linux-x64/~/programming_languages/common-lisp/core/algorithms/distributed_sort/src/distributed-sort-tmpAAURSO1.fasl
; compilation finished in 0:00:00.015
; compiling file "~/programming_languages/common-lisp/core/algorithms/distributed_sort/tests/distributed-sort-test.lisp" (written 30 DEC 2026 05:10:17 PM):

; wrote ~/.cache/common-lisp/sbcl-2.6.5.roswell-linux-x64/~/programming_languages/common-lisp/core/algorithms/distributed_sort/tests/distributed-sort-test-tmp5GEXGEG5.fasl
; compilation finished in 0:00:00.011
```

**Salida real / Actual output** (pruebas, código de salida `0`):

```text
Running test suite DISTRIBUTED-SORT-SUITE
 Running test COUNTING-SORT ..
 Running test RADIX-SORT ...
 Running test BUCKET-SORT ...
 Running test SHELL-SORT ..
 Running test BUCKET-AND-RADIX-SORT-DUPLICATES ..
 Running test ALL-SORTS-EMPTY-AND-SINGLE ........
 Running test ALL-SORTS-COMMON-INPUT ....
 Running test ALL-SORTS-ABSENT-INPUT ........
 Did 32 checks.
    Pass: 32 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)
```

**ES:** La compilación no emitió warnings ni errores (`STYLE-WARNING` incluidos). Las salidas se copiaron de la última ejecución real.

**EN:** Compilation emitted no warnings or errors (including `STYLE-WARNING`). Outputs were copied from the last real run.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad (peor caso) / Complexity (worst case) | Notas / Notes |
|---|---|---|---|
| `counting-sort` | `vector → vector` (o `nil`) | $\Theta(n + k)$, $k = \max + 1$; espacio $O(n + k)$ | Estable; in-place sobre la entrada / Stable; in-place on the input |
| `radix-sort` | `vector → vector` (o `nil`) | $\Theta(n + d(n + 10))$ con $d \ge 1$ | LSD decimal; `d = 0` si el máximo es 0 / decimal LSD; `d = 0` if the maximum is 0 |
| `bucket-sort` | `vector → vector` (o `nil`) | $O(n^2)$; $O(n + \sum n_i^2)$ por distribución / by distribution | `n` cubetas; inserción propia estricta / `n` buckets; own strict insertion |
| `shell-sort` | `vector → vector` (o `nil`) | $O(n^2)$; espacio $O(1)$ auxiliar / auxiliary space | No estable; brechas $\lfloor gap/2 \rfloor$ / Not stable; halving gaps |
| `maximum` (interna / internal) | `vector → element` | $\Theta(n)$ | Precondición: vector no vacío / Precondition: non-empty vector |
| `insertion-sort` (interna / internal) | `vector → vector` | $O(b^2)$ por cubeta de tamaño $b$ / per bucket of size $b$ | Ordena in-place y devuelve la cubeta / Sorts in place and returns the bucket |
| `counting-sort-by-digit` (interna / internal) | `vector, exp → vector` | $\Theta(n + 10)$ | Una pasada estable de radix / One stable radix pass |

**Representación / Representation:** vectores de Common Lisp (`simple-vector` o vectores con `fill-pointer`), con enteros no negativos. Las listas no se aceptan porque el código usa `aref`. / Common Lisp vectors (simple or with fill pointer) of non-negative integers. Lists are not accepted because the code uses `aref`.

### Idea, invariantes y coste / Idea, invariants and cost

**ES — Counting.** La idea es contar cuántas veces aparece cada clave y acumular esos conteos: el valor acumulado en `c[v]` es la posición final exclusiva del grupo de `v`. La tabla acumulada se recorre de derecha a izquierda para colocar cada elemento en la última posición libre de su grupo; por eso los iguales conservan su orden (estabilidad). Invariante: al procesar `arr[i]`, las posiciones ya ocupadas en `output` son exactamente las de los elementos de índice mayor que `i`. Termina porque cada bucle tiene un contador acotado. Coste: `Θ(n + k)` en el peor caso, con espacio extra `O(n + k)`; un máximo grande vuelve la tabla costosa aunque la entrada sea corta.

**EN — Counting.** The idea is to count how often each key appears and accumulate those counts: the prefix value at `c[v]` is the exclusive end of `v`'s group. The prefix table is traversed right to left to place each element at the last free position of its group, so equal values keep their order (stability). Invariant: when processing `arr[i]`, the positions already filled in `output` are exactly those of elements with index greater than `i`. It terminates because every loop has a bounded counter. Cost: `Θ(n + k)` worst case, with `O(n + k)` extra space; a large maximum makes the table expensive even for a short input.

**Ejemplo / Worked example** (`#(2 0 2 1)`, `n = 4`, `k = 3`): `counts = [1, 1, 2]`, prefix `[1, 2, 4]`. Lectura de derecha a izquierda / Right-to-left reading: `1 → output[1]`, `2 (índice 2) → output[3]`, `0 → output[0]`, `2 (índice 0) → output[2]`. Resultado / Result: `#(0 1 2 2)`. El `2` del índice 0 queda antes que el del índice 2, como exige la estabilidad.

**ES — Radix LSD.** Ordenar por el dígito menos significativo, y luego por el siguiente, con una pasada estable por dígito: al final queda ordenado por el número completo porque cada pasada respeta el orden de la anterior entre iguales de su dígito. Invariante: tras la pasada `j`, la secuencia está ordenada por los `j` dígitos menos significativos. Termina porque `exp` crece por 10 y el bucle se detiene cuando `max / exp` vale 0. Coste: `Θ(n + d(n + 10))` con `d` pasadas; espacio `O(n + 10)`, suponiendo aritmética de dígitos de coste constante.

**EN — Radix LSD.** Sort by the least significant digit, then the next one, with one stable pass per digit: the final result is sorted by the whole number because each pass keeps the previous order among equal digits. Invariant: after pass `j`, the sequence is sorted by its `j` least significant digits. It terminates because `exp` multiplies by 10 and the loop stops when `max / exp` is 0. Cost: `Θ(n + d(n + 10))` with `d` passes; space `O(n + 10)`, assuming constant-cost digit arithmetic.

**Ejemplo / Worked example** (`#(21 12 11)`): unidades / units: `[21, 11, 12]`; decenas / tens: `[11, 12, 21]`. Resultado / Result: `#(11 12 21)`.

**ES — Bucket.** Repartir los valores en `n` cubetas por rango, con `bucket = floor(x * n / (max + 1))`. Las cubetas son intervalos ordenados entre sí, así que basta ordenar cada una y concatenarlas. Invariante: todo valor de la cubeta `i` es menor que todo valor de la cubeta `i+1`. La inserción por cubeta es estricta (`>`), lo que conserva el orden de iguales. Termina porque cada bucle recorre un rango finito. Coste: `O(n²)` en el peor caso (muchos valores en una misma cubeta en orden inverso); `O(n + Σnᵢ²)` por distribución, y esperado lineal solo bajo hipótesis de distribución uniforme. Espacio `O(n)`.

**EN — Bucket.** Distribute values into `n` range buckets with `bucket = floor(x * n / (max + 1))`. Buckets are ordered intervals relative to each other, so sorting each one and concatenating suffices. Invariant: every value in bucket `i` is smaller than every value in bucket `i+1`. Per-bucket insertion is strict (`>`), preserving the order of equals. It terminates because each loop covers a finite range. Cost: `O(n²)` worst case (many values in one bucket in reverse order); `O(n + Σnᵢ²)` by distribution, expected linear only under uniform-distribution assumptions. Space `O(n)`.

**Ejemplo / Worked example** (`#(8 2 4 1)`, `n = 4`, `max = 8`): índices / indices `3, 0, 1, 0` → bucket 0: `[2, 1]` → `[1, 2]`; bucket 1: `[4]`; bucket 3: `[8]`. Resultado / Result: `#(1 2 4 8)`.

**ES — Shell.** Insertion sort aplicado a subsecuencias separadas por `gap`, con `gap` = mitad, mitad de la mitad… hasta 1. Con `gap = 1` la última pasada es un insertion sort sobre toda la secuencia, de modo que el resultado queda ordenado. Invariante: tras cada pasada, cada subsecuencia de paso `gap` está ordenada. Termina porque `gap` decrece hasta 0. Coste en peor caso `O(n²)` para esta secuencia de brechas, con `O(1)` variables auxiliares. No es estable: los desplazamientos a distancia `gap` pueden alterar el orden de iguales.

**EN — Shell.** Insertion sort applied to subsequences separated by `gap`, with `gap` = half, half of half… down to 1. With `gap = 1` the final pass is an insertion sort over the whole sequence, so the result is sorted. Invariant: after each pass, every subsequence with step `gap` is sorted. It terminates because `gap` decreases to 0. Worst-case cost `O(n²)` for this gap sequence, with `O(1)` auxiliary variables. It is not stable: shifts over distance `gap` can reorder equal values.

**Ejemplo / Worked example** (`#(12 34 54 2 3)`): `gap = 2` → `#(3 2 12 34 54)`; `gap = 1` → `#(2 3 12 34 54)`.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Ordenar in-place y devolver el mismo vector | Devolver siempre una copia nueva / Always return a new copy | La especificación permite ambas formas; in-place evita una copia `O(n)` extra y se refleja en la prueba, que copia cada entrada / The spec allows both; in-place avoids an extra `O(n)` copy and the tests copy each input |
| `nil` como indicador de entrada nula | `-1` o `Option` / `Maybe` / `-1` or `Option` / `Maybe` | `-1` no es un vector y no cabe en el tipo de salida; `nil` es distinto de `#()` sin envoltorio / `-1` is not a vector and does not fit the output type; `nil` differs from `#()` without a wrapper |
| Una suite FiveAM con grupos por algoritmo y casos compartidos | Un archivo por algoritmo / One file per algorithm | La especificación no exige separación física; los casos comunes se ejecutan con `make-cases` y la misma aserción / The spec does not require physical separation; common cases run through `make-cases` with the same assertion |
| Helpers `maximum`, `insertion-sort`, `counting-sort-by-digit` no exportados | Exportarlos para pruebas unitarias / Export them for unit tests | Solo se exportan las cuatro operaciones del contrato; las pruebas usan las operaciones públicas / Only the four contract operations are exported; tests use public operations |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| Entrada nula devuelve «-1 cuando el tipo lo permite» / Null input returns "-1 when the type permits" | Devuelve `nil`; la entrada `#()` devuelve `#()` / Returns `nil`; input `#()` returns `#()` | El resultado es un vector o `nil`; `-1` no cabe en ese tipo. `nil` no colisiona con ningún resultado válido / The result is a vector or `nil`; `-1` does not fit that type. `nil` collides with no valid result |
| Pseudocódigo: `if exp > div(max, 10): break` en radix / Pseudocode: `break` guard in radix | Omitido; el bucle termina por `(plusp (floor max exp))` / Omitted; the loop ends on `(plusp (floor max exp))` | Es una guarda contra desbordamiento. Con enteros de precisión arbitraria no hay desbordamiento, y la condición del bucle da las mismas pasadas: si `exp > max / 10`, el siguiente `max / (10·exp)` ya es 0 / It guards overflow. Common Lisp integers are arbitrary precision, and the loop condition yields the same passes |
| `src/`, `test/`, `run_tests` / `src/`, `test/`, `run_tests` | `src/`, `tests/`, `run-tests.lisp` en la raíz / `src/`, `tests/`, `run-tests.lisp` at root | Convención ASDF/FiveAM de las bases del lenguaje / ASDF/FiveAM convention of the same-language bases |
| `distributed_sort.ext`, `counting_sort(arr)` / `distributed_sort.ext`, `counting_sort(arr)` | Paquete `distributed-sort`; símbolos `counting-sort`, `radix-sort`, `bucket-sort`, `shell-sort` exportados / Package `distributed-sort`; exported symbols `counting-sort`, etc. | Nombres en `lisp-case`, según `language_characteristics.tsv` para Common Lisp / `lisp-case` names, per `language_characteristics.tsv` for Common Lisp |
| Entrada indexable / Indexable sequence | Solo vectores (`aref`); listas no soportadas / Vectors only (`aref`); lists unsupported | Declarado como representación del módulo / Declared as the module's representation |
| Mutabilidad no especificada / Mutability not specified | Las operaciones modifican `arr` y lo devuelven; el vacío y el unitario devuelven el mismo objeto / Operations mutate `arr` and return it; empty and single-element inputs return the same object | Permitido por la especificación («una salida nueva o una modificación in-place deben conservar el contrato»). El contrato se cumple con el valor devuelto / Allowed by the spec; the contract holds for the returned value |

**ES:** Sobre la ausencia de `Option`/`Maybe`: no se usan. Common Lisp distingue `nil` de `#()` por identidad y tipo, así que la restricción de Fase 1 no obliga a envolver. **EN:** `Option`/`Maybe` are not used. Common Lisp distinguishes `nil` from `#()` by identity and type, so the Phase 1 restriction does not require a wrapper.

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `counting-sort` | entrada nula / null input | `nil` | `(counting-sort nil)` → `NIL` |
| `radix-sort` | entrada nula / null input | `nil` | `(radix-sort nil)` → `NIL` |
| `bucket-sort` | entrada nula / null input | `nil` | `(bucket-sort nil)` → `NIL` |
| `shell-sort` | entrada nula / null input | `nil` | `(shell-sort nil)` → `NIL` |
| Las cuatro / All four | vacío `#()` (no es fallo) / empty `#()` (not a failure) | devuelve `#()` / returns `#()` | `(counting-sort #())` → `#()` |
| Las cuatro / All four | valor negativo (fuera del dominio) / negative value (outside the domain) | No definido por la especificación; no se valida / Not defined by the spec; not validated | `counting-sort` indexaría con un índice negativo: queda fuera del dominio / would index with a negative index: outside the domain |

**ES:** Las entradas nulas no lanzan excepciones. Los valores negativos son precondición del dominio común, no un indicador de fallo. **EN:** Null inputs raise no exceptions. Negative values are a precondition of the common domain, not a failure indicator.

---

## ✅ Cobertura de pruebas / Test coverage

Unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner: cada operación exportada es una unidad; los casos comunes (vacío, unitario, `[3, 0, 3, 1]`, ausente) se aplican a las cuatro; los específicos, a su algoritmo. Todo está en un único archivo (`tests/distributed-sort-test.lisp`), con la suite `DISTRIBUTED-SORT-SUITE` y el runner `run-tests.lisp`.

Each exported operation is a unit; the common cases (empty, single, `[3, 0, 3, 1]`, absent) apply to all four; specific cases apply to their algorithm. Everything lives in one file (`tests/distributed-sort-test.lisp`), suite `DISTRIBUTED-SORT-SUITE`, runner `run-tests.lisp`.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|:--:|---|---|
| `counting_sort` `[4, 2, 2, 8, 3, 3, 1]` | Sí / Yes | `COUNTING-SORT` · «sorts duplicates» | — |
| `radix_sort` `[170, 45, 75, 90, 802, 24, 2, 66]` | Sí / Yes | `RADIX-SORT` · «sorts mixed digit counts» | — |
| `shell_sort` `[12, 34, 54, 2, 3]` | Sí / Yes | `SHELL-SORT` · «sorts values» | — |
| `counting_sort` `[0, 0, 1, 0]` | Sí / Yes | `COUNTING-SORT` · «sorts zeros» | — |
| `bucket_sort` `[8, 2, 4, 1]` | Sí / Yes | `BUCKET-SORT` · «sorts values» | — |
| `bucket_sort` `[5, 5, 5, 5]` | Sí / Yes | `BUCKET-SORT` · «keeps equal values» | — |
| `bucket_sort` `[2, 1, 0, 16]` | Sí / Yes | `BUCKET-SORT` · «sorts with an outlier» | — |
| `bucket_sort`, `radix_sort` `[1000, 0, 10, 1000]` | Sí / Yes | `BUCKET-AND-RADIX-SORT-DUPLICATES` | Caso compartido por dos operaciones / shared by two operations |
| `radix_sort` `[21, 12, 11]` | Sí / Yes | `RADIX-SORT` · «sorts by each digit» | — |
| `radix_sort` `[0, 0]` | Sí / Yes | `RADIX-SORT` · «keeps zeros» | — |
| `shell_sort` `[4, 0, 5, 1, 6, 2, 7, 3]` | Sí / Yes | `SHELL-SORT` · «sorts interleaved values» | — |
| Todos: vacío `[]` y unitario `[5]` / All: empty `[]` and single `[5]` | Sí / Yes | `ALL-SORTS-EMPTY-AND-SINGLE` | 4 operaciones × 2 entradas / 4 operations × 2 inputs |
| Todos: `[3, 0, 3, 1]` / All: `[3, 0, 3, 1]` | Sí / Yes | `ALL-SORTS-COMMON-INPUT` | — |
| Todos, si es representable: entrada ausente / All, if representable: absent input | Sí / Yes | `ALL-SORTS-ABSENT-INPUT` | Comprueba `NIL` y que difiere de `#()` / Checks `NIL` and that it differs from `#()` |

**ES:** Los 14 casos de la especificación están cubiertos; ninguno se omite. Los 32 checks de FiveAM son aserciones, no casos: un caso compartido por varias operaciones genera una aserción por operación. Los criterios de estabilidad no son observables con enteros iguales; se verifican por construcción (recorrido de derecha a izquierda en counting y pasadas estables en radix), no con las pruebas.

**EN:** All 14 specification cases are covered; none is omitted. The 32 FiveAM checks are assertions, not cases: a case shared by several operations yields one assertion per operation. Stability criteria are not observable with equal integers; they are verified by construction (right-to-left traversal in counting and stable passes in radix), not by the tests.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| `asdf:test-system` (vía `test-op`) no propaga el fallo al proceso / `asdf:test-system` (via `test-op`) does not propagate failure to the process | Un fallo no detiene un script que solo use ASDF / A failure does not stop a script that only uses ASDF | Usar `ros run --load run-tests.lisp`, que sale con `1` / Use `ros run --load run-tests.lisp`, which exits with `1` |
| `counting-sort` necesita una tabla de tamaño `max + 1` / `counting-sort` needs a table of size `max + 1` | Un máximo grande consume memoria aunque `n` sea pequeño / A large maximum uses memory even when `n` is small | Precondición de la referencia; otra estrategia requiere otro análisis / Precondition of the reference; another strategy needs its own analysis |
| Solo vectores; listas no soportadas / Vectors only; lists unsupported | Las listas provocan error de tipo por `aref` / Lists raise a type error through `aref` | Representación declarada; convertir antes con `coerce` / Declared representation; convert first with `coerce` |

---

## 📝 Notas de implementación / Implementation Notes

**ES — Recursión y TCO.** No hay recursión: todos los recorridos son `loop`/`do`/`dotimes`. Por eso no depende de TCO.

**EN — Recursion and TCO.** There is no recursion: all traversals are `loop`/`do`/`dotimes`. It therefore does not depend on TCO.

**ES — Propiedad y copias.** Las operaciones trabajan sobre el vector recibido y lo devuelven. Las cubetas y el arreglo de conteos son auxiliares locales. Ninguna operación llama a `sort`, `stable-sort` ni a otra ordenación de la biblioteca.

**EN — Ownership and copies.** The operations work on the received vector and return it. Buckets and the count array are local auxiliaries. No operation calls `sort`, `stable-sort` or any other library sort.

**ES — Memoria.** No hay liberación manual: el recolector de SBCL reclama las cubetas y los conteos al salir de cada operación. Las cubetas son vectores ajustables con `fill-pointer` y crecen con `vector-push-extend` (añadido amortizado constante).

**EN — Memory.** There is no manual release: SBCL's garbage collector reclaims the buckets and counts when each operation returns. Buckets are adjustable vectors with `fill-pointer` that grow with `vector-push-extend` (amortized constant append).

**ES — Aritmética.** Common Lisp usa enteros de precisión arbitraria: `max + 1`, `value * n`, `exp * 10` no desbordan. Por eso se omite la guarda de desbordamiento del pseudocódigo (ver _Adaptaciones_).

**EN — Arithmetic.** Common Lisp uses arbitrary-precision integers: `max + 1`, `value * n` and `exp * 10` do not overflow. That is why the pseudocode's overflow guard is omitted (see _Adaptations_).

**ES — Pruebas.** Cada caso recibe una copia de su entrada (`copy-seq`), porque las operaciones modifican el vector. `run-tests` devuelve el resultado de `run!`, que es `NIL` ante cualquier fallo; `run-tests.lisp` convierte ese valor en código de salida `1`. Verificado con una suite deliberadamente fallida en memoria: `run!` devolvió `NIL`.

**EN — Tests.** Each case receives a copy of its input (`copy-seq`), because the operations modify the vector. `run-tests` returns the value of `run!`, which is `NIL` on any failure; `run-tests.lisp` turns that value into exit code `1`. Checked with a deliberately failing in-memory suite: `run!` returned `NIL`.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`09_Distributed_Sort.md`](https://yorche3.github.io/programming_languages/core/algorithms/09_Distributed_Sort/) |
| Guía de variantes / Variants guide | [`09_Distributed_Sort.md`](https://yorche3.github.io/programming_languages/implementations/09_Distributed_Sort/) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`README.md`](../data_structures_basics/README.md): forma del proyecto (ASDF, `src/`, `tests/`, `run-tests.lisp`), uso de FiveAM y comando `ros run` / project layout (ASDF, `src/`, `tests/`, `run-tests.lisp`), FiveAM usage and the `ros run` command |
| Segunda base del lenguaje / Second language reference | `numbers` — [`README.md`](../../foundations/numbers/README.md): estructura de las secciones del README y convención de pruebas agregadas por `run-tests.lisp` / README section structure and the convention of aggregated tests run by `run-tests.lisp` |
| Adaptaciones idiomáticas / Idiomatic adaptations | `AGENT_Template.md` (monorepo, sección de adaptaciones) / monorepo, adaptations section |
| Documentación oficial del lenguaje / Language official docs | No consultada en este paso / Not consulted in this step |

**ES:** Las bases se usaron como referencia de forma. Cada una aportó lo indicado arriba y ninguna se copió. `numbers` no aporta en este módulo más que la forma del README. / **EN:** The bases were used as form references. Each contributed what is stated above and none was copied. `numbers` contributes only README form here.
