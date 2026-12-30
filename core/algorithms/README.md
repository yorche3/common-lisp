# Algorithms Pure — Common Lisp

Implementación de la fase [Algorithms Pure](https://yorche3.github.io/programming_languages/ROADMAP/#fase-1--algoritmos-puros--algorithms-pure-) en **Common Lisp**, ejecutado con **Roswell (ros)** sobre **SBCL** y probado con **FiveAM**.

---

## 📂 Módulos / Modules

| Módulo | Estado | Descripción / Description |
|--------|--------|---------------------------|
| [`naive_sort/`](naive_sort/) | ✅ | **Ordenamiento elemental** ($O(n^2)$): `selection-sort`, `bubble-sort`, `insertion-sort`. / **Elementary sorting** ($O(n^2)$): `selection-sort`, `bubble-sort`, `insertion-sort`. |
| [`data_structures_basics/`](data_structures_basics/) | ✅ | **Estructuras de datos fundamentales**: `node`, `linked-list`, `stack`, `queue`. / **Fundamental data structures**: `node`, `linked-list`, `stack`, `queue`. |
| [`data_structures_advanced/`](data_structures_advanced/) | ✅ | **Estructuras de datos avanzadas**: `tree-node`, `binary-tree`, `neighbor-node`, `graph-node`, `graph`. / **Advanced data structures**: `tree-node`, `binary-tree`, `neighbor-node`, `graph-node`, `graph`. |
| [`efficient_sort/`](efficient_sort/) | ✅ | **Ordenamientos eficientes** ($O(n \log n)$): `quick-sort`, `merge-sort`, `heap-sort`, `red-black-tree-sort`; heap plano y LLRB con nodos propios. / **Efficient sorting** ($O(n \log n)$): `quick-sort`, `merge-sort`, `heap-sort`, `red-black-tree-sort`; flat heap and LLRB with own nodes. |
| [`distributed_sort/`](distributed_sort/) | ✅ | **Ordenamientos distribuidos** (enteros no negativos): `counting-sort`, `radix-sort`, `bucket-sort`, `shell-sort`. / **Distributed sorting** (non-negative integers): `counting-sort`, `radix-sort`, `bucket-sort`, `shell-sort`. |

---

## 🚀 Compilación y ejecución / Build & Run

Cada módulo contiene sus propios comandos. Por ejemplo / Each module has its own commands. For example:

```bash
cd common-lisp/core/algorithms/naive_sort
ros run --load run-tests.lisp --eval '(uiop:quit)'

# Ordenamientos eficientes / Efficient sorting (463 comprobaciones / checks)
cd common-lisp/core/algorithms/efficient_sort
ros run --load run-tests.lisp --eval '(uiop:quit)'

# Ordenamientos distribuidos / Distributed sorting (32 comprobaciones / checks)
cd common-lisp/core/algorithms/distributed_sort
ros run --load run-tests.lisp --eval '(uiop:quit)'
```

---

## 📝 Notas de implementación / Implementation Notes

**ES:** Common Lisp es un lenguaje con fuerte tradición funcional; el idioma evita la mutación cuando es razonable, por lo que los algoritmos devuelven una copia ordenada en lugar de ordenar in-place (la especificación permite ambas variantes). El indicador de fallo es `nil`. Las implementaciones usan `loop` y `rotatef`, sin invocar `sort` de la biblioteca estándar. El sistema base no tiene dependencias externas; `fiveam` se usa solo para pruebas.

**EN:** Common Lisp has a strong functional tradition; the idiom avoids mutation when reasonable, so the algorithms return a sorted copy instead of sorting in place (the specification allows both variants). The failure indicator is `nil`. Implementations use `loop` and `rotatef`, without calling the standard library's `sort`. The base system has no external dependencies; `fiveam` is used only for testing.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

*[← Volver a Core](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
