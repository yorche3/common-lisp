;;;; efficient_sort: modulo 08 en Common Lisp.
;;;; Contrato: quick-sort y heap-sort ordenan en el sitio y devuelven el mismo
;;;; vector; merge-sort y red-black-tree-sort devuelven un simple-vector nuevo
;;;; sin tocar el de entrada. nil es ausencia y devuelve nil; el vector vacio
;;;; #() es presencia y se devuelve ordenado.
;;;; Superficie de prueba interna, no exportada: heap-build, sift-down,
;;;; llrb-insert y append-in-order. sift-down exige 0 <= root < n <= (length
;;;; arr) y, ante una llamada invalida, devuelve nil sin mutar nada.

(uiop:define-package efficient-sort
  (:use #:cl)
  (:export #:quick-sort
           #:merge-sort
           #:heap-sort
           #:red-black-tree-sort))
(in-package #:efficient-sort)

;; Nodo propio del modulo: cada clave distinta crea un nodo y un duplicado solo
;; incrementa COUNT. El color describe el enlace entrante (LLRB 2-3), por eso
;; toda operacion construye nodos nuevos en vez de mutar los compartidos.
(defstruct red-black-node
  "Nodo del arbol izquierdo-rojo: clave, multiplicidad, color y dos hijos."
  key
  (count 1)
  (color :red)
  left
  right)

;;; ---------------------------------------------------------------------------
;;; Quick sort: Hoare con pivote central sobre el lado menor.
;;; ---------------------------------------------------------------------------

(defun %partition (arr low high)
  "simple-vector, Integer, Integer -> Integer. Devuelve la frontera J con
LOW <= J < HIGH; no es la posicion final del pivote."
  (let ((pivot (aref arr (+ low (floor (- high low) 2))))
        (i low)
        (j high))
    (loop
      (loop while (and (< i high) (< (aref arr i) pivot))
            do (incf i))
      (loop while (and (> j low) (> (aref arr j) pivot))
            do (decf j))
      (when (>= i j)
        (return j))
      (rotatef (aref arr i) (aref arr j))
      (incf i)
      (decf j))))

(defun %quick-help (arr low high)
  "simple-vector, Integer, Integer -> nil. Ordena ARR[LOW..HIGH] inclusive y
recursiona sobre el lado menor, asi la profundidad queda en O(log n)."
  (loop while (< low high)
        do (let ((p (%partition arr low high)))
             (if (< (- p low) (- high p 1))
                 (progn
                   (%quick-help arr low p)
                   (setf low (1+ p)))
                 (progn
                   (%quick-help arr (1+ p) high)
                   (setf high p))))))

(defun quick-sort (arr)
  "simple-vector o nil -> simple-vector o nil. Ordena en el sitio y devuelve el
mismo vector; nil es ausencia."
  (when arr
    (%quick-help arr 0 (1- (length arr)))
    arr))

;;; ---------------------------------------------------------------------------
;;; Merge sort: dividir por div(n,2), ordenar y mezclar (estable).
;;; ---------------------------------------------------------------------------

(defun %merge-runs (arr buf lo mid hi)
  "simple-vector, simple-vector, Integer, Integer, Integer, Integer -> nil.
Mezcla los tramos [LO..MID] y [MID+1..HI] de ARR en BUF y los devuelve a ARR;
el tramo izquierdo gana los empates, asi la mezcla es estable."
  (let ((i lo)
        (j (1+ mid))
        (k lo))
    (loop while (and (<= i mid) (<= j hi))
          do (if (<= (aref arr i) (aref arr j))
                 (progn
                   (setf (aref buf k) (aref arr i))
                   (incf i))
                 (progn
                   (setf (aref buf k) (aref arr j))
                   (incf j)))
          do (incf k))
    (loop while (<= i mid)
          do (setf (aref buf k) (aref arr i))
          do (incf i)
          do (incf k))
    (loop while (<= j hi)
          do (setf (aref buf k) (aref arr j))
          do (incf j)
          do (incf k))
    (loop for l from lo to hi
          do (setf (aref arr l) (aref buf l)))))

(defun %merge-rec (arr buf lo hi)
  "simple-vector, simple-vector, Integer, Integer -> nil. Ordena ARR[LO..HI]
inclusive usando BUF como buffer de mezcla."
  (when (< lo hi)
    (let ((mid (+ lo (floor (- hi lo) 2))))
      (%merge-rec arr buf lo mid)
      (%merge-rec arr buf (1+ mid) hi)
      (%merge-runs arr buf lo mid hi))))

(defun merge-sort (arr)
  "simple-vector o nil -> simple-vector o nil. Devuelve un vector nuevo con las
mismas claves ordenadas; el vector de entrada no se modifica y nil es ausencia."
  (when arr
    (let* ((n (length arr))
           (result (make-array n)))
      (loop for i from 0 below n
            do (setf (aref result i) (aref arr i)))
      (when (> n 1)
        (%merge-rec result (make-array n) 0 (1- n)))
      result)))

;;; ---------------------------------------------------------------------------
;;; Heap sort: max-heap implicito en el vector (nodos implicitos, sin enlaces).
;;; ---------------------------------------------------------------------------

(defun sift-down (arr n root)
  "simple-vector, Integer, Integer -> simple-vector o nil. Restaura la
propiedad de max-heap en las N primeras posiciones bajando ROOT por el hijo
mayor; si la llamada es invalida (0 <= root < n <= (length arr) no se cumple)
devuelve nil sin mutar el vector."
  (when (and arr (plusp n) (<= n (length arr)) (<= 0 root) (< root n))
    (loop with cur = root
          while (< cur (floor n 2))
          do (let* ((left (1+ (* 2 cur)))
                    (right (1+ left))
                    (largest (if (and (< right n)
                                      (> (aref arr right) (aref arr left)))
                                 right
                                 left)))
               (when (<= (aref arr largest) (aref arr cur))
                 (return))
               (rotatef (aref arr cur) (aref arr largest))
               (setf cur largest)))
    arr))

(defun heap-build (arr)
  "simple-vector o nil -> simple-vector o nil. Max-heap bottom-up: para
i = div(n,2)-1 hasta 0 se aplica SIFT-DOWN; sin cambios si la longitud es <= 1."
  (when arr
    (let ((n (length arr)))
      (loop for i from (1- (floor n 2)) downto 0
            do (sift-down arr n i)))
    arr))

(defun heap-sort (arr)
  "simple-vector o nil -> simple-vector o nil. Ordena en el sitio y devuelve el
mismo vector: construye el max-heap y extrae el maximo al final del tramo
activo; nil es ausencia."
  (when arr
    (heap-build arr)
    (let ((n (length arr)))
      (loop for end from (1- n) downto 1
            do (rotatef (aref arr 0) (aref arr end))
            do (sift-down arr end 0)))
    arr))

;;; ---------------------------------------------------------------------------
;;; Arbol rojo-negro LLRB 2-3: insercion recursiva y sin punteros al padre.
;;; ---------------------------------------------------------------------------

;; is_red(node): NIL es falso y no se lee ningun campo de NIL.
(defun %red-p (node)
  "red-black-node o nil -> Boolean. Verdadero solo para un nodo rojo."
  (and node (eq (red-black-node-color node) :red)))

(defun %mk (key count color left right)
  "Integer, Integer, Keyword, nodo o nil, nodo o nil -> red-black-node. Copia
de nodo con los campos indicados; el original nunca se muta."
  (make-red-black-node :key key :count count :color color :left left :right right))

;; llrb_rotate_left(node): child = node.right; node.right = child.left;
;; child.left = node; child.color = node.color; node.color = :red
(defun %rotate-left (node)
  "red-black-node -> red-black-node. Rotacion izquierda; el color del enlace
pasa al nuevo raiz."
  (let ((child (red-black-node-right node)))
    (%mk (red-black-node-key child)
         (red-black-node-count child)
         (red-black-node-color node)
         (%mk (red-black-node-key node)
              (red-black-node-count node)
              :red
              (red-black-node-left node)
              (red-black-node-left child))
         (red-black-node-right child))))

;; llrb_rotate_right(node): espejo de la rotacion izquierda.
(defun %rotate-right (node)
  "red-black-node -> red-black-node. Rotacion derecha; el color del enlace pasa
al nuevo raiz."
  (let ((child (red-black-node-left node)))
    (%mk (red-black-node-key child)
         (red-black-node-count child)
         (red-black-node-color node)
         (red-black-node-left child)
         (%mk (red-black-node-key node)
              (red-black-node-count node)
              :red
              (red-black-node-right child)
              (red-black-node-right node)))))

;; llrb_flip_colors(node): el nodo y sus dos hijos alternan de color.
(defun %flip-colors (node)
  "red-black-node -> red-black-node. Alterna el color del nodo y de sus dos
hijos; la insercion garantiza que ambos existen y son rojos."
  (flet ((opposite (color)
           (if (eq color :red) :black :red)))
    (let ((left (red-black-node-left node))
          (right (red-black-node-right node)))
      (%mk (red-black-node-key node)
           (red-black-node-count node)
           (opposite (red-black-node-color node))
           (%mk (red-black-node-key left)
                (red-black-node-count left)
                (opposite (red-black-node-color left))
                (red-black-node-left left)
                (red-black-node-right left))
           (%mk (red-black-node-key right)
                (red-black-node-count right)
                (opposite (red-black-node-color right))
                (red-black-node-left right)
                (red-black-node-right right))))))

;; llrb_insert(node, value): a duplicate only grows COUNT and the three repair
;; rules run in order, because a rotation can expose the next one.
(defun llrb-insert (node value)
  "red-black-node o nil, Integer -> red-black-node. Nueva raiz del subarbol;
puede ser roja, asi que la insercion completa pinta la raiz de negro."
  (if (null node)
      (make-red-black-node :key value)
      (let* ((node (cond
                     ((< value (red-black-node-key node))
                      (%mk (red-black-node-key node)
                           (red-black-node-count node)
                           (red-black-node-color node)
                           (llrb-insert (red-black-node-left node) value)
                           (red-black-node-right node)))
                     ((> value (red-black-node-key node))
                      (%mk (red-black-node-key node)
                           (red-black-node-count node)
                           (red-black-node-color node)
                           (red-black-node-left node)
                           (llrb-insert (red-black-node-right node) value)))
                     (t (%mk (red-black-node-key node)
                             (1+ (red-black-node-count node))
                             (red-black-node-color node)
                             (red-black-node-left node)
                             (red-black-node-right node)))))
             (rotated (if (and (%red-p (red-black-node-right node))
                               (not (%red-p (red-black-node-left node))))
                          (%rotate-left node)
                          node))
             (left (red-black-node-left rotated))
             (rotated (if (and (%red-p left) (%red-p (red-black-node-left left)))
                          (%rotate-right rotated)
                          rotated)))
        (if (and (%red-p (red-black-node-left rotated))
                 (%red-p (red-black-node-right rotated)))
            (%flip-colors rotated)
            rotated))))

;; append_in_order(node, result): emision in-order repetida COUNT veces.
(defun append-in-order (node result)
  "red-black-node o nil, vector ajustable con fill-pointer -> vector. Empuja las
claves en orden, cada una repetida COUNT veces; el coste es O(n)."
  (when node
    (append-in-order (red-black-node-left node) result)
    (dotimes (i (red-black-node-count node))
      (vector-push-extend (red-black-node-key node) result))
    (append-in-order (red-black-node-right node) result))
  result)

(defun red-black-tree-sort (arr)
  "simple-vector o nil -> simple-vector o nil. Inserta cada clave en un arbol
izquierdo-rojo de referencia y emite el recorrido in-order en un vector nuevo;
el vector de entrada no se modifica y nil es ausencia."
  (when arr
    (let ((root (reduce (lambda (node value)
                          ;; Insercion completa: la raiz devuelta se pinta de
                          ;; negro. LLRB-INSERT siempre devuelve un nodo recien
                          ;; construido, asi que mutar su color no comparte.
                          (let ((inserted (llrb-insert node value)))
                            (setf (red-black-node-color inserted) :black)
                            inserted))
                        arr
                        :initial-value nil))
          (result (make-array 0 :adjustable t :fill-pointer 0)))
      (append-in-order root result)
      (coerce result 'simple-vector))))
