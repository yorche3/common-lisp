# Efficient Sort — Common Lisp

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **Common Lisp**, ejecutada con **Roswell (ros)** sobre **SBCL** y probada con **FiveAM**.

**ES:** Implementa manualmente los cuatro ordenamientos de la especificación — **Quick Sort** (Hoare, pivote central), **Merge Sort** (top-down estable), **Heap Sort** (max-heap plano) y **red-black tree sort** (LLRB 2-3 con nodos propios y contador de duplicados) — sobre `simple-vector` de enteros. `nil` representa la ausencia; el vector vacío `#()` es una entrada presente.

**EN:** Implements the specification's four sorts by hand — **Quick Sort** (Hoare, middle pivot), **Merge Sort** (stable, top-down), **Heap Sort** (flat max-heap), and **red-black tree sort** (LLRB 2-3 with own nodes and a duplicate counter) — over `simple-vector` of integers. `nil` represents absence; the empty vector `#()` is a present input.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| `efficient-sort.asd` | Sistemas ASDF: `efficient-sort` (código) y `efficient-sort/tests` (pruebas con `test-op`) / ASDF systems: `efficient-sort` (code) and `efficient-sort/tests` (tests with `test-op`) |
| `src/efficient-sort.lisp` | Implementación de las cuatro operaciones y de la superficie interna de prueba / Implementation of the four operations and the internal test surface |
| `tests/efficient-sort-test.lisp` | Suite FiveAM: 6 tests y 463 comprobaciones / FiveAM suite: 6 tests and 463 checks |
| `run-tests.lisp` | Carga el sistema de pruebas y ejecuta la suite / Loads the test system and runs the suite |
| `.gitignore` | Archivos compilados excluidos (`*.fasl`, etc.) / Ignored compiled files (`*.fasl`, etc.) |

**ES — Desviación de ubicación:** la especificación propone `test/efficient_sort_test.ext` y `test/run_tests.ext`. El proyecto usa `tests/` (carpeta que esperan los sistemas ASDF de este submódulo), nombres en `kebab-case` (`efficient-sort.lisp`, `efficient-sort-test.lisp`) y un único `run-tests.lisp` en la raíz del módulo, que es el runner real. No existe `tests/run_tests.lisp`.

**EN — Location deviation:** the specification proposes `test/efficient_sort_test.ext` and `test/run_tests.ext`. The project uses `tests/` (the folder the ASDF systems in this submodule expect), `kebab-case` file names (`efficient-sort.lisp`, `efficient-sort-test.lisp`), and a single `run-tests.lisp` at the module root, which is the real runner. There is no `tests/run_tests.lisp`.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto se creó a mano sobre **ASDF** y **FiveAM**, sin dependencias externas salvo `fiveam` en el sistema de pruebas. El sistema principal no importa módulos anteriores ni usa funciones de la biblioteca estándar para ordenar, buscar o seleccionar (`sort`, `min`, `max`): todas las comparaciones del algoritmo son `<`, `>` e igualdad explícitas. El almacenamiento es `simple-vector`, con acceso e intercambio `O(1)` mediante `aref` y `rotatef`.

**EN:** The project was created by hand on **ASDF** and **FiveAM**, with no external dependencies other than `fiveam` in the test system. The main system imports no earlier modules and uses no standard-library sort, search, or selection routine (`sort`, `min`, `max`): every algorithmic comparison is an explicit `<`, `>`, or equality. Storage is `simple-vector`, with `O(1)` access and swapping through `aref` and `rotatef`.

**ES:** El paquete `efficient-sort` exporta únicamente la API de dominio pedida (`quick-sort`, `merge-sort`, `heap-sort`, `red-black-tree-sort`). Los ayudantes de paso e inspección (`heap-build`, `sift-down`, `llrb-insert`, `append-in-order`) y el nodo `red-black-node` existen en el mismo paquete sin exportar; la suite los alcanza con `efficient-sort::`, que es la **Vía A** (pruebas internas del módulo) que la especificación autoriza.

**EN:** The `efficient-sort` package exports only the requested domain API (`quick-sort`, `merge-sort`, `heap-sort`, `red-black-tree-sort`). The step and inspection helpers (`heap-build`, `sift-down`, `llrb-insert`, `append-in-order`) and the `red-black-node` node live in the same package without being exported; the suite reaches them through `efficient-sort::`, which is **Path A** (internal module tests) authorized by the specification.

---

## 📄 Configuración clave / Key Configuration

**ES:** `efficient-sort.asd` declara `efficient-sort` sin dependencias y `efficient-sort/tests` con `fiveam`. El sistema principal declara `test-op` para que `(asdf:test-system :efficient-sort)` ejecute la suite.

**EN:** `efficient-sort.asd` declares `efficient-sort` with no dependencies and `efficient-sort/tests` with `fiveam`. The main system declares `test-op` so that `(asdf:test-system :efficient-sort)` runs the suite.

```common-lisp
(defsystem "efficient-sort"
  :depends-on ()
  :components ((:module "src"
                :components ((:file "efficient-sort"))))
  :in-order-to ((test-op (test-op "efficient-sort/tests"))))

(defsystem "efficient-sort/tests"
  :depends-on ("efficient-sort" "fiveam")
  :components ((:module "tests"
                :components ((:file "efficient-sort-test"))))
  :perform (test-op (op c) (uiop:symbol-call :efficient-sort/tests :run-tests)))
```

**ES:** La suite usa una sola suite FiveAM (`efficient-sort-suite`) con seis grupos: `mutable-sorts-in-place` (quick y heap), `copying-sorts-preserve-input` (merge y rojo-negro), `absent-input-returns-absent`, `heap-invariants-after-build-and-each-extraction`, `red-black-invariants-after-each-insertion` y `red-black-reference-shapes`. Cada grupo fabrica vectores nuevos con `fresh-vector`, así que no comparte estado mutable entre casos.

**EN:** The suite uses one FiveAM suite (`efficient-sort-suite`) with six groups: `mutable-sorts-in-place` (quick and heap), `copying-sorts-preserve-input` (merge and red-black), `absent-input-returns-absent`, `heap-invariants-after-build-and-each-extraction`, `red-black-invariants-after-each-insertion`, and `red-black-reference-shapes`. Each group builds fresh vectors with `fresh-vector`, so no mutable state is shared between cases.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
# Compilación estática con SBCL vía Roswell / Static compilation with SBCL via Roswell
ros run --eval '(asdf:load-asd (truename "efficient-sort.asd"))' \
        --eval '(asdf:compile-system :efficient-sort :force t)' \
        --eval '(asdf:compile-system :efficient-sort/tests :force t)' \
        --eval '(uiop:quit)'

# Ejecución de pruebas / Run tests
ros run --load run-tests.lisp --eval '(uiop:quit)'
```

**Salida real / Actual output:**

```text
; compiling file "~/programming_languages/common-lisp/core/algorithms/efficient_sort/src/efficient-sort.lisp" (written 01 DEC 2026 05:19:02 PM):

; wrote ~/.cache/common-lisp/sbcl-2.6.5.roswell-linux-x64~/programming_languages/common-lisp/core/algorithms/efficient_sort/src/efficient-sort-tmpAAURSO1.fasl
; compilation finished in 0:00:00.029
; compiling file "~/programming_languages/common-lisp/core/algorithms/efficient_sort/tests/efficient-sort-test.lisp" (written 01 DEC 2026 03:35:53 PM):

; wrote ~/.cache/common-lisp/sbcl-2.6.5.roswell-linux-x64~/programming_languages/common-lisp/core/algorithms/efficient_sort/tests/efficient-sort-test-tmp5GEXGEG5.fasl
; compilation finished in 0:00:00.018
```

```text
Running test suite EFFICIENT-SORT-SUITE
 Running test MUTABLE-SORTS-IN-PLACE ........................................................................................................................................................................
 Running test COPYING-SORTS-PRESERVE-INPUT ........................................................................................................................................................................
 Running test ABSENT-INPUT-RETURNS-ABSENT ................
 Running test HEAP-INVARIANTS-AFTER-BUILD-AND-EACH-EXTRACTION ..........................................................................
 Running test RED-BLACK-INVARIANTS-AFTER-EACH-INSERTION .................................
 Running test RED-BLACK-REFERENCE-SHAPES ....
 Did 463 checks.
    Pass: 463 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)
```

**ES:** La compilación no emite warnings ni errores. Las rutas del directorio personal se abrevian como `~`; el resto de la salida está copiado de la última ejecución real.

**EN:** Compilation emits no warnings or errors. Home-directory paths are abbreviated as `~`; the rest of the output is copied from the last real run.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick-sort` | `simple-vector` o `nil` → mismo `simple-vector` o `nil` | $O(n \log n)$ promedio, $O(n^2)$ peor / average, worst | In-place: devuelve el vector de entrada / In-place: returns the input vector. Pila $O(\log n)$ por recursión sobre la partición menor / $O(\log n)$ stack via smaller-partition recursion |
| `merge-sort` | `simple-vector` o `nil` → `simple-vector` nuevo o `nil` | $O(n \log n)$ en todos los casos / all cases | Copia la entrada, mezcla top-down con buffer auxiliar $O(n)$; estable / Copies input, top-down merge with $O(n)$ buffer; stable |
| `heap-sort` | `simple-vector` o `nil` → mismo `simple-vector` o `nil` | $O(n \log n)$ peor / worst | In-place; max-heap plano sin estructura enlazada; `sift-down` iterativo con $O(1)$ auxiliar / In-place; flat max-heap, no linked structure; iterative `sift-down` with $O(1)$ auxiliary |
| `red-black-tree-sort` | `simple-vector` o `nil` → `simple-vector` nuevo o `nil` | Construcción $O(n \log(d+1))$, emisión $\Theta(n)$ / build, emission | Preserva la entrada; árbol LLRB 2-3 con `count`; memoria $O(n)$ / Preserves input; LLRB 2-3 tree with `count`; $O(n)$ memory |
| `heap-build` *(interna / internal)* | `simple-vector` o `nil` → mismo vector o `nil` | $O(n)$ | Construcción bottom-up; superficie de prueba / Bottom-up construction; test surface |
| `sift-down` *(interna / internal)* | `simple-vector`, `n`, `root` → vector o `nil` | $O(\log n)$ | Valida `0 <= root < n <= (length arr)`; si no, `nil` sin mutar / Validates bounds; otherwise `nil` without mutation |
| `llrb-insert` *(interna / internal)* | nodo o `nil`, entero → nodo raíz / node or `nil`, integer → root node | $O(\log(d+1))$ | No pinta la raíz; la inserción completa la ennegrece / Does not blacken the root; the completed insertion does |
| `append-in-order` *(interna / internal)* | nodo o `nil`, vector con *fill-pointer* → vector | $\Theta(n)$ | Emite cada clave `count` veces / Emits each key `count` times |

**ES:** `d` es el número de claves distintas y `n` el de valores. Las cotas suponen comparaciones e intercambios de coste constante sobre `simple-vector`. Las tres últimas filas no forman API pública: son la superficie mínima que la suite usa para verificar invariantes del heap y del árbol.

**EN:** `d` is the number of distinct keys and `n` the number of values. The bounds assume constant-cost comparisons and swaps on `simple-vector`. The last three rows are not a public API: they are the minimal surface the suite uses to verify heap and tree invariants.

### Quick Sort — separar antes de ordenar / separate before sorting

**ES:** El pivote no conoce su posición final; solo separa valores menores y mayores. `%partition` fija `pivot = arr[low + div(high - low, 2)]`, mantiene el índice `i` avanzando desde `low` y `j` retrocediendo desde `high`, intercambia los elementos que están del lado equivocado y avanza ambos índices incluso en igualdad. Cuando `i >= j` devuelve `j`, una frontera con `low <= j < high`, no la posición final del pivote. El invariante de la partición es que todo lo situado a la izquierda de `i` es `<= pivot` y todo lo situado a la derecha de `j` es `>= pivot`. `%quick-help` recursiona solo sobre la partición menor e itera sobre la mayor, de modo que la pila queda en $O(\log n)$; el trabajo total sigue siendo $O(n \log n)$ promedio y $O(n^2)$ peor, porque el pivote central no garantiza la mediana.

**EN:** The pivot does not know its final position; it only separates smaller and larger values. `%partition` sets `pivot = arr[low + div(high - low, 2)]`, keeps index `i` moving up from `low` and `j` moving down from `high`, swaps items on the wrong side, and advances both indices even on equality. When `i >= j` it returns `j`, a boundary with `low <= j < high`, not the pivot's final position. The partition invariant is that everything left of `i` is `<= pivot` and everything right of `j` is `>= pivot`. `%quick-help` recurses only into the smaller partition and iterates over the larger, keeping the stack at $O(\log n)$; total work remains $O(n \log n)$ on average and $O(n^2)$ in the worst case, since a middle pivot does not guarantee the median.

**ES — Ejemplo razonado:** en `[2, 3, 1]`, `pivot = 3`. Las exploraciones dejan `i = 2` y `j = 1`, así que la función devuelve `1`: `[2, 1 | 3]`. La parte derecha ya está en su lugar relativo; solo falta ordenar `[2, 1]`, y no se requiere fusión porque todo lo izquierdo es `<=` todo lo derecho. Termina porque cada subproblema es estrictamente menor y `low < high` acota la recursión.

**EN — Worked example:** in `[2, 3, 1]`, `pivot = 3`. The scans leave `i = 2` and `j = 1`, so the function returns `1`: `[2, 1 | 3]`. The right part is already in relative place; only `[2, 1]` remains, and no merge is needed because everything left is `<=` everything right. It terminates because every subproblem is strictly smaller and `low < high` bounds recursion.

### Merge Sort — ordenar antes de unir / sort before joining

**ES:** `merge-sort` copia la entrada a un vector nuevo y ordena esa copia con `%merge-rec`, que divide por `mid = lo + div(hi - lo, 2)` y mezcla los dos tramos con `%merge-runs` sobre un buffer del mismo tamaño. La fusión elige la cabeza izquierda cuando `arr[i] <= arr[j]`, lo que conserva el orden relativo de apariciones iguales: es la estabilidad. El invariante de la fusión es que el prefijo escrito está ordenado y contiene exactamente los elementos consumidos de ambos tramos; al agotar uno y volcar el resto, la salida queda ordenada y con la multiplicidad completa. La división por mitades da $O(\log n)$ niveles y cada nivel cuesta $O(n)$, así que el total es $O(n \log n)$ con independencia del orden inicial. La copia inicial y el buffer acumulan $O(n)$ memoria auxiliar sobre la salida.

**EN:** `merge-sort` copies the input into a new vector and sorts that copy with `%merge-rec`, which splits at `mid = lo + div(hi - lo, 2)` and merges the two runs with `%merge-runs` over an equally sized buffer. The merge picks the left head when `arr[i] <= arr[j]`, preserving the relative order of equal occurrences: that is stability. The merge invariant is that the written prefix is sorted and holds exactly the items consumed from both runs; when one run empties, the remainder is copied, leaving the output sorted with full multiplicity. Halving gives $O(\log n)$ levels and each level costs $O(n)$, so the total is $O(n \log n)$ regardless of input order. The initial copy and the buffer account for $O(n)$ auxiliary memory on top of the output.

**ES — Ejemplo razonado:** `[4, 1, 3, 2]` se divide en `[4, 1]` y `[3, 2]`, que se ordenan como `[1, 4]` y `[2, 3]`; la fusión escribe `1`, `2`, `3`, `4`. En la implementación, la copia de la entrada se ordena dentro de `result`: `%merge-rec` trabaja sobre `result` con un buffer `(make-array n)` y el vector de entrada nunca se escribe.

**EN — Worked example:** `[4, 1, 3, 2]` splits into `[4, 1]` and `[3, 2]`, sorted as `[1, 4]` and `[2, 3]`; the merge writes `1`, `2`, `3`, `4`. In the implementation, the input copy is sorted inside `result`: `%merge-rec` works on `result` with a `(make-array n)` buffer, and the input vector is never written.

### Heap Sort — conservar solo el orden necesario / retain only the needed order

**ES:** Una cola de prioridad atiende por prioridad, no por llegada. `heap-sort` usa un **max-heap plano**: los nodos son implícitos en el vector, con hijos `2i + 1` y `2i + 2`, sin objetos enlazados. La única invariante es padre `>=` hijos; los hermanos no se comparan entre sí. `heap-build` recorre de `div(n, 2) - 1` hasta `0` aplicando `sift-down`, de modo que al procesar un padre sus subárboles ya son heaps. `sift-down` intercambia el padre con el **mayor** de sus hijos y desciende hasta una hoja o un padre suficientemente grande; elegir el menor no repararía el nivel. La construcción cuesta $O(n)$ porque la mayoría de los nodos son hojas y pocos descienden varios niveles.

**EN:** A priority queue serves by priority, not by arrival. `heap-sort` uses a **flat max-heap**: nodes are implicit in the vector, with children `2i + 1` and `2i + 2`, and no linked objects. The only invariant is parent `>=` children; siblings are not compared. `heap-build` walks from `div(n, 2) - 1` down to `0` applying `sift-down`, so a parent's subtrees are already heaps. `sift-down` swaps the parent with its **larger** child and descends to a leaf or a sufficiently large parent; choosing the smaller child would not repair the level. Building costs $O(n)$ because most nodes are leaves and few descend several levels.

**ES:** Al ordenar se intercambia la raíz máxima con el último elemento activo y se reduce el heap con `sift-down arr end 0`. El invariante es «prefijo heap, sufijo ordenado, todo valor del prefijo `<=` todo valor del sufijo». Cada extracción cuesta $O(\log n)$ y hay $n - 1$, así que el total es $O(n \log n)$; `sift-down` es iterativo y usa $O(1)$ auxiliar. No se emplea in-order: el heap `[3, 1, 2]` daría `1, 3, 2`.

**EN:** Sorting swaps the maximum root with the last active item and shrinks the heap with `sift-down arr end 0`. The invariant is "heap prefix, sorted suffix, every prefix value `<=` every suffix value." Each extraction costs $O(\log n)$ and there are $n - 1$, so the total is $O(n \log n)$; `sift-down` is iterative with $O(1)$ auxiliary space. In-order is not used: heap `[3, 1, 2]` would yield `1, 3, 2`.

**ES — Ejemplo razonado:** `[2, 1, 3]` se convierte en heap `[3, 1, 2]`; se intercambia la raíz y el último: `[2, 1 | 3]`; `sift-down` deja `[2, 1 | 3]` (ya es heap del prefijo) y la siguiente extracción produce `[1 | 2, 3]`. La suite verifica la propiedad padre/hijos y el sufijo ordenado después de construir y tras cada extracción, con tamaños pares e impares.

**EN — Worked example:** `[2, 1, 3]` becomes heap `[3, 1, 2]`; root and last are swapped: `[2, 1 | 3]`; `sift-down` leaves `[2, 1 | 3]` (already a heap on the prefix) and the next extraction yields `[1 | 2, 3]`. The suite checks parent/child order and the sorted suffix after building and after each extraction, using even and odd sizes.

### Rojo-negro y LLRB — ordenar enlaces sin formar una cadena / order links without forming a chain

**ES:** Un ABB sin balance puede formar una cadena con entradas crecientes y costar $O(n^2)$ en total. El rojo-negro acota la altura con dos reglas: todos los caminos tienen la misma altura negra y ningún nodo rojo tiene hijos rojos. LLRB 2-3 interpreta un enlace rojo izquierdo como la unión de dos nodos binarios en un nodo lógico, y usa tres reparaciones locales tras insertar en rojo: rotación izquierda si hay enlace derecho rojo sin hermano izquierdo rojo, rotación derecha si hay dos rojos izquierdos consecutivos, y cambio de colores si ambos hijos son rojos. La inserción completa pinta la raíz de negro. Las rotaciones preservan el orden porque la secuencia in-order de claves no cambia.

**EN:** An unbalanced BST can form a chain on increasing input and cost $O(n^2)$ overall. Red-black rules bound height in two ways: all paths have the same black height and no red node has red children. LLRB 2-3 treats a red left link as joining two binary nodes into one logical node, and applies three local repairs after a red insertion: left rotation when a red right link has no red left sibling, right rotation on two consecutive left reds, and color flipping when both children are red. A completed insertion blackens the root. Rotations preserve order because the in-order key sequence does not change.

**ES:** El nodo propio `red-black-node` guarda `key`, `count` (multiplicidad positiva), `color` (`:red` o `:black`), `left` y `right`; no tiene `parent`. Una clave repetida solo incrementa `count`, no crea nodo. `append-in-order` emite izquierda, la clave repetida `count` veces y derecha, con coste $\Theta(n)$ sobre un vector ajustable con *fill-pointer*. Construir cuesta $O(n \log(d + 1))$ con $O(d)$ nodos; emitir, $\Theta(n)$. La suite comprueba tras **cada inserción completa** el orden ABB con límites de ancestros, raíz negra, ausencia de rojo-rojo, igual altura negra, contadores positivos cuya suma coincide con las inserciones y ausencia de enlaces rojos derechos.

**EN:** The module's own `red-black-node` holds `key`, `count` (positive multiplicity), `color` (`:red` or `:black`), `left`, and `right`; it has no `parent`. A repeated key only increments `count` rather than creating a node. `append-in-order` emits left, the key repeated `count` times, then right, at $\Theta(n)$ cost over an adjustable vector with a fill pointer. Building costs $O(n \log(d + 1))$ with $O(d)$ nodes; emission, $\Theta(n)$. The suite checks after **every completed insertion** the BST order with ancestor bounds, black root, no red-red links, equal black height, positive counts summing to the insertion count, and no right-leaning red links.

**ES — Ejemplo razonado:** insertar `1`, `2` produce raíz `2` negra con hijo `1` rojo izquierdo (rotación izquierda); insertar `3` termina con raíz `2`, hijos `1` y `3`, ambos negros (cambio de colores). Reinsertar `2` aumenta su contador en la raíz. Un in-order de `[2, 2, 1, 3, 2]` emite `1`, `2`, `2`, `2`, `3`, que es el orden de la especificación.

**EN — Worked example:** inserting `1`, then `2` yields black root `2` with red left child `1` (left rotation); inserting `3` ends with root `2` and children `1` and `3`, both black (color flip). Reinserting `2` increments its count at the root. An in-order of `[2, 2, 1, 3, 2]` emits `1`, `2`, `2`, `2`, `3`, which is the specification's order.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Nodos LLRB reconstruidos en cada actualización / LLRB nodes rebuilt on every update | Mutar `left`, `right`, `color` de los nodos compartidos / Mutating shared nodes' `left`, `right`, `color` | Las rotaciones reutilizan subárboles ya construidos; reconstruir el camino evita que la reparación de una inserción altere nodos compartidos, hace inspeccionable el árbol desde la suite y cuesta $O(\log d)$ nodos nuevos por inserción, sin cambiar el orden asintótico. La raíz recién devuelta se ennegrece con `setf` porque nadie más la referencia. / Rotations reuse already-built subtrees; rebuilding the path prevents one insertion's repair from altering shared nodes, keeps the tree inspectable from the suite, and costs $O(\log d)$ new nodes per insertion without changing asymptotic order. The freshly returned root is blackened with `setf` because nothing else references it. |
| `defstruct` para `red-black-node` / `defstruct` for `red-black-node` | `defclass` o celdas `cons` / `defclass` or `cons` cells | `defstruct` da accesores `O(1)`, predicado de tipo y constructores con campos nombrados sin protocolos adicionales; los campos quedan accesibles por nombre, que es lo que la inspección de pruebas necesita. / `defstruct` gives `O(1)` accessors, a type predicate, and named-field constructors without extra protocols; fields remain reachable by name, which is what test inspection needs. |
| Vector plano `simple-vector` / Flat `simple-vector` | Listas enlazadas / Linked lists | El acceso e intercambio `O(1)` de `aref`/`rotatef` sostiene las cotas de quick y heap; una lista indexada por recorrido degradaría el heap a $O(n^2 \log n)$. En merge y rojo-negro, la salida nueva también es un `simple-vector`, reutilizable sin conversión. / `O(1)` `aref`/`rotatef` access and swapping support the quick and heap bounds; a traversal-indexed list would degrade the heap to $O(n^2 \log n)$. In merge and red-black, the new output is also a `simple-vector`, reusable without conversion. |
| Una sola suite FiveAM con seis grupos / One FiveAM suite with six groups | Un archivo por algoritmo / One file per algorithm | Los cuatro contratos comparten la tabla de casos y los mismos vectores de entrada; una suite con seis grupos evita duplicar los casos y el runner la ejecuta completa, sin perder la traza por grupo. / The four contracts share the case table and the same input vectors; one suite with six groups avoids duplicating cases and the runner executes it whole without losing per-group traceability. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `test/efficient_sort_test.ext` y `test/run_tests.ext` | `tests/efficient-sort-test.lisp` y `run-tests.lisp` en la raíz / `tests/efficient-sort-test.lisp` and `run-tests.lisp` at the root | Convención de los sistemas ASDF y de FiveAM en este submódulo; el runner real es un único script que carga el sistema de pruebas. / Convention of ASDF systems and FiveAM in this submodule; the real runner is a single script that loads the test system. |
| Nombres `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` | `quick-sort`, `merge-sort`, `heap-sort`, `red-black-tree-sort` | `kebab-case` es la notación de símbolos documentada para `common-lisp` en `canonical_names.tsv`; el comportamiento observable no cambia. / `kebab-case` is the symbol notation documented for `common-lisp` in `canonical_names.tsv`; observable behaviour is unchanged. |
| `absent` como ausencia conceptual | `nil` | Common Lisp no distingue tipos de valor nulos: `nil` es el indicador natural y nunca colisiona con una entrada válida, porque toda entrada presente es un `simple-vector` (incluido `#()`). `nil` también es la lista vacía, así que pasar la lista vacía es, por contrato, pasar ausencia. / Common Lisp has no distinct nullable value types: `nil` is the natural indicator and never collides with a valid input, because every present input is a `simple-vector` (including `#()`). `nil` is also the empty list, so passing the empty list is, by contract, passing absence. |
| `merge_sort` divide con `slice(arr, 0, mid)` y `slice(arr, mid, size)` / `merge_sort` splits with two slices | Copia única a `result` y mezcla top-down sobre `result` con un buffer / Single copy into `result`, then top-down merge over `result` with a buffer | Evita copias repetidas de cada nivel conservando $O(n \log n)$ y estabilidad; la entrada no se modifica porque la copia es la que se ordena. / Avoids repeated per-level copies while keeping $O(n \log n)$ and stability; the input is untouched because the copy is what gets sorted. |
| `quick_sort_help` con recursión e iteración sobre la partición mayor / `quick_sort_help` with recursion and iteration over the larger partition | `loop while` que recurre sobre la menor y actualiza `low`/`high` / `loop while` recursing into the smaller part and updating `low`/`high` | SBCL no garantiza TCO general, pero no hace falta: la recursión no final es sobre la partición menor y la mayor se resuelve en el bucle, así la pila queda $O(\log n)$. / SBCL does not guarantee general TCO, but none is needed: the non-tail recursion is on the smaller partition and the larger one runs in the loop, so the stack stays $O(\log n)$. |
| `llrb_insert` muta `node.left`, `node.right`, `node.color` / `llrb_insert` mutates the node fields | `%mk` construye un nodo nuevo con los campos indicados; solo la raíz recién devuelta se ennegrece / `%mk` builds a new node with the given fields; only the freshly returned root is blackened | Evita que una reparación modifique subárboles compartidos y permite que la suite inspeccione árboles intermedios; conserva las tres reglas LLRB y su coste asintótico. / Prevents a repair from modifying shared subtrees and lets the suite inspect intermediate trees; keeps LLRB's three rules and asymptotic cost. |
| `sift_down` público que asume límites válidos / public `sift_down` assuming valid bounds | `sift-down` valida `0 <= root < n <= (length arr)` y devuelve `nil` sin mutar ante una llamada inválida / `sift-down` validates `0 <= root < n <= (length arr)` and returns `nil` without mutation on an invalid call | La especificación exige proteger los límites si el helper se expone como superficie de prueba; `nil` no es un éxito disfrazado y no toca el vector. / The specification requires guarding bounds when the helper is exposed as a test surface; `nil` is not disguised success and leaves the vector untouched. |
| Emisión con `append` amortizado o salida preasignada / emission with amortized `append` or preallocated output | `append-in-order` empuja a un vector ajustable con *fill-pointer* y la salida se convierte con `coerce` / `append-in-order` pushes into an adjustable fill-pointer vector and the output is converted with `coerce` | `vector-push-extend` es amortizado `O(1)` y la conversión final es `O(n)`, así la emisión total sigue siendo $\Theta(n)$. / `vector-push-extend` is amortized `O(1)` and the final conversion is `O(n)`, so total emission remains $\Theta(n)$. |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick-sort` | Entrada ausente / Absent input | `nil` | `(quick-sort nil) ; => nil` |
| `merge-sort` | Entrada ausente / Absent input | `nil` | `(merge-sort nil) ; => nil` |
| `heap-sort` | Entrada ausente / Absent input | `nil` | `(heap-sort nil) ; => nil` |
| `red-black-tree-sort` | Entrada ausente / Absent input | `nil` | `(red-black-tree-sort nil) ; => nil` |
| `heap-build` | Entrada ausente / Absent input | `nil` | `(heap-build nil) ; => nil` |
| `sift-down` | Límites inválidos (`0 <= root < n <= (length arr)` no se cumple) / Invalid bounds | `nil` sin mutar / `nil` without mutation | `(sift-down #(1 2) 5 0) ; => nil` |
| Todas / All | Entrada vacía presente / Present empty input | `#()` (no `nil`) / `#()` (not `nil`) | `(quick-sort #()) ; => #()` |

**ES:** No hay códigos numéricos ni booleanos de éxito y no se lanzan excepciones para validar entradas. `nil` es un falso nativo que aquí codifica ausencia, no un estado booleano de resultado.

**EN:** There are no numeric or boolean success codes and no exceptions are raised to validate inputs. `nil` is a native false here encoding absence, not a boolean result status.

---

## ✅ Cobertura de pruebas / Test coverage

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(12 11 13 5 6 7)`; grupos in-place y copia / groups in-place and copying |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(4 10 3 5 1 4)` |
| Todos iguales / All equal | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(5 5 5)` |
| Ascendente / Ascending | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(1 2 3 4 5)` |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(9 8 7 6 5 4)` |
| Secuencias de tamaño impar y par / Odd and even sized sequences | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(3 1 2)` y `(4 2 1 3)` |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(0 -5 7 -2 3)` |
| Dos elementos / Two elements | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(2 1)`, `(1 2)` y `(1 1)` |
| Negativos repetidos / Repeated negatives | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125` | `(-1 0 -1)` |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `tests/efficient-sort-test.lisp:109`, `:125`, `:141` | `(1)` y `()`; el vacío presente también se distingue de `nil` / `(1)` and `()`; present empty is also distinguished from `nil` |
| Entrada ausente / Absent input | Sí / Yes | `tests/efficient-sort-test.lisp:141` | `nil`, separado de `()` , `(0)` y `(-1)` / `nil`, separate from `()` , `(0)`, and `(-1)` |
| Invariantes de heap tras construir y cada extracción / Heap invariants after build and each extraction | Sí / Yes | `tests/efficient-sort-test.lisp:164` | Grupo `heap-invariants-after-build-and-each-extraction`; 8 entradas pares e impares / group; 8 even and odd inputs |
| Invariantes rojo-negro tras cada inserción completa / Red-black invariants after each completed insertion | Sí / Yes | `tests/efficient-sort-test.lisp:242` | Grupo `red-black-invariants-after-each-insertion`; 6 secuencias / group; 6 sequences |
| Formas de referencia LLRB / LLRB reference shapes | Sí / Yes | `tests/efficient-sort-test.lisp:254` | `[1,2]`, `[3,2,1]`, `[3,1,2]`, `[2,2,1,3,2]` |

**ES — Trazabilidad:** la unidad es el módulo `efficient-sort`; las variantes son las cuatro operaciones con su contrato de propiedad (quick/heap in-place, merge/rojo-negro copia) y los ayudantes internos de heap y árbol. Los casos de ordenamiento se comparten solo dentro de cada contrato: `mutable-sorts-in-place` aplica los 14 casos a quick y heap; `copying-sorts-preserve-input` aplica los mismos 14 a merge y rojo-negro; `absent-input-returns-absent` prueba los cuatro con `nil`. Los grupos de invariantes y de formas de referencia son específicos de heap y LLRB. Todos viven en `tests/efficient-sort-test.lisp`, se registran en `efficient-sort-suite` y el runner `run-tests.lisp`/`efficient-sort/tests:run-tests` ejecuta la suite completa y propaga su fallo al proceso.

**EN — Traceability:** the unit is the `efficient-sort` module; the variants are the four operations with their ownership contract (quick/heap in-place, merge/red-black copying) plus the internal heap and tree helpers. Sorting cases are shared only within each contract: `mutable-sorts-in-place` runs all 14 cases for quick and heap; `copying-sorts-preserve-input` runs the same 14 for merge and red-black; `absent-input-returns-absent` tests all four with `nil`. The invariant and reference-shape groups are specific to the heap and LLRB. All live in `tests/efficient-sort-test.lisp`, are registered in `efficient-sort-suite`, and the `run-tests.lisp`/`efficient-sort/tests:run-tests` runner executes the whole suite and propagates its failure to the process.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Tipado dinámico sin comprobación estática de elementos / Dynamic typing without static element checks | La suite cubre el dominio de enteros con los casos de la especificación; un objeto no entero dentro del vector fallaría en tiempo de ejecución / The suite covers the integer domain with the specification cases; a non-integer object inside the vector would fail at runtime | La especificación no exige validación exhaustiva de tipos; `aref` y las comparaciones numéricas mantienen el dominio dentro de los casos probados. / The specification does not require exhaustive type validation; `aref` and numeric comparisons keep the domain within the tested cases. |
| Recursión no final en merge, árbol y quick / Non-tail recursion in merge, tree, and quick | SBCL no garantiza TCO general; cada nivel consume pila / SBCL does not guarantee general TCO; each level consumes stack | Las profundidades son $O(\log n)$ en merge y árbol y $O(\log n)$ en quick por recursión sobre la parte menor; no hay recursión lineal sobre $n$. / Depths are $O(\log n)$ in merge and the tree and $O(\log n)$ in quick through smaller-part recursion; there is no linear recursion over $n$. |

---

## 📝 Notas de implementación / Implementation Notes

**ES:**
- **Representación y propiedad.** Quick y heap mutan y devuelven el mismo `simple-vector`; merge y rojo-negro devuelven un `simple-vector` nuevo y no escriben en la entrada, incluso en `#()` y singleton.
- **Ausencia.** `nil` es el indicador de ausencia. Toda entrada presente es un `simple-vector`, así que `#()` se distingue de `nil` sin envoltorios ni centinelas.
- **Heap.** Los nodos son implícitos: el vector es el heap. `sift-down` es iterativo y solo usa variables enteras, por lo que el auxiliar es $O(1)$.
- **Árbol.** `red-black-node` es un `defstruct` propio con `key`, `count`, `color`, `left` y `right`. Las reparaciones reconstruyen los nodos del camino; `red-black-tree-sort` ennegrece la raíz devuelta por `llrb-insert`. La emisión usa `vector-push-extend` y `coerce` a `simple-vector`, es decir, `O(n)` amortizado.
- **Pruebas.** La suite usa la Vía A: accede con `efficient-sort::` a `heap-build`, `sift-down`, `llrb-insert`, `append-in-order` y a los accesores del nodo. La comprobación de invariantes vive en `tests/`, no en `src/`; el grupo `red-black-invariants-after-each-insertion` recorre el árbol con límites de ancestros y cuenta la altura negra sin un booleano opaco.

**EN:**
- **Representation and ownership.** Quick and heap mutate and return the same `simple-vector`; merge and red-black return a new `simple-vector` and never write the input, including `#()` and singletons.
- **Absence.** `nil` is the absence indicator. Every present input is a `simple-vector`, so `#()` is distinguished from `nil` without wrappers or sentinels.
- **Heap.** Nodes are implicit: the vector is the heap. `sift-down` is iterative and uses only integer variables, so auxiliary space is $O(1)$.
- **Tree.** `red-black-node` is an own `defstruct` with `key`, `count`, `color`, `left`, and `right`. Repairs rebuild the nodes along the path; `red-black-tree-sort` blackens the root returned by `llrb-insert`. Emission uses `vector-push-extend` and `coerce` to `simple-vector`, that is, amortized `O(n)`.
- **Tests.** The suite uses Path A: it reaches `heap-build`, `sift-down`, `llrb-insert`, `append-in-order`, and the node accessors through `efficient-sort::`. The invariant checks live in `tests/`, not in `src/`; `red-black-invariants-after-each-insertion` walks the tree with ancestor bounds and counts black height without an opaque boolean.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_. / **EN:** Every specification case has its row in _Test coverage_.
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`README.md`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [Common Lisp Hyperspec (ANSI CL)](http://www.lispworks.com/documentation/HyperSpec/) |
