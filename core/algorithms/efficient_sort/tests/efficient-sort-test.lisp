(defpackage efficient-sort/tests
  (:use :cl
        :efficient-sort
        :fiveam)
  (:export #:run-tests))
(in-package :efficient-sort/tests)

(def-suite efficient-sort-suite
  :description "Suite of tests for quick, merge, heap and red-black tree sort")
(in-suite efficient-sort-suite)

(defstruct sort-case
  name
  standard-input
  standard-output)

(defparameter sort-cases
  (list
   (make-sort-case :name "unordered sequence"
                   :standard-input '(12 11 13 5 6 7)
                   :standard-output '(5 6 7 11 12 13))
   (make-sort-case :name "sequence with duplicates"
                   :standard-input '(4 10 3 5 1 4)
                   :standard-output '(1 3 4 4 5 10))
   (make-sort-case :name "all equal"
                   :standard-input '(5 5 5)
                   :standard-output '(5 5 5))
   (make-sort-case :name "ascending"
                   :standard-input '(1 2 3 4 5)
                   :standard-output '(1 2 3 4 5))
   (make-sort-case :name "reverse-ordered sequence"
                   :standard-input '(9 8 7 6 5 4)
                   :standard-output '(4 5 6 7 8 9))
   (make-sort-case :name "odd-sized sequence"
                   :standard-input '(3 1 2)
                   :standard-output '(1 2 3))
   (make-sort-case :name "even-sized sequence"
                   :standard-input '(4 2 1 3)
                   :standard-output '(1 2 3 4))
   (make-sort-case :name "sequence with negatives"
                   :standard-input '(0 -5 7 -2 3)
                   :standard-output '(-5 -2 0 3 7))
   (make-sort-case :name "two elements unordered"
                   :standard-input '(2 1)
                   :standard-output '(1 2))
   (make-sort-case :name "two elements ordered"
                   :standard-input '(1 2)
                   :standard-output '(1 2))
   (make-sort-case :name "two equal elements"
                   :standard-input '(1 1)
                   :standard-output '(1 1))
   (make-sort-case :name "repeated negatives"
                   :standard-input '(-1 0 -1)
                   :standard-output '(-1 -1 0))
   (make-sort-case :name "single element"
                   :standard-input '(1)
                   :standard-output '(1))
   (make-sort-case :name "empty sequence"
                   :standard-input '()
                   :standard-output '())))

(defparameter absent-distinct-inputs '((0) (-1) ()))

(defparameter heap-inputs
  '((12 11 13 5 6 7)
    (4 10 3 5 1 4)
    (9 8 7 6 5 4)
    (0 -5 7 -2 3)
    (4 2 1 3)
    (3 1 2)
    (2 1)
    (1)))

(defparameter tree-insertion-inputs
  '((1 2)
    (3 2 1)
    (3 1 2)
    (1 2 3 4 5 6 7)
    (7 6 5 4 3 2 1)
    (2 2 1 3 2)))

(defun fresh-vector (items)
  (coerce items 'simple-vector))

(defun frequencies-equal-p (first-items second-items)
  (equal (sort (copy-list first-items) #'<)
         (sort (copy-list second-items) #'<)))

(defun mutable-sorters ()
  (list (cons "quick-sort" #'quick-sort)
        (cons "heap-sort" #'heap-sort)))

(defun copying-sorters ()
  (list (cons "merge-sort" #'merge-sort)
        (cons "red-black-tree-sort" #'red-black-tree-sort)))

(defun check-sorted-output (subject case-name output expected-items input-items)
  (is (typep output 'simple-vector)
      "~A should return a simple vector for ~A" subject case-name)
  (when (typep output 'simple-vector)
    (is (= (length output) (length expected-items))
        "~A should preserve the length for ~A" subject case-name)
    (is (frequencies-equal-p (coerce output 'list) input-items)
        "~A should preserve the frequencies for ~A" subject case-name)
    (is (equalp output (fresh-vector expected-items))
        "~A should return ~S for ~A, but returned ~S"
        subject expected-items case-name output)))

(test mutable-sorts-in-place
  (dolist (sorter (mutable-sorters))
    (dolist (case sort-cases)
      (let* ((subject (car sorter))
             (input (fresh-vector (sort-case-standard-input case)))
             (output (funcall (cdr sorter) input)))
        (check-sorted-output subject (sort-case-name case) output
                             (sort-case-standard-output case)
                             (sort-case-standard-input case))
        (is (eq output input)
            "~A should keep the identity of the input for ~A"
            subject (sort-case-name case))
        (is (equalp input (fresh-vector (sort-case-standard-output case)))
            "~A should leave the sorted contents in the input for ~A"
            subject (sort-case-name case))))))

(test copying-sorts-preserve-input
  (dolist (sorter (copying-sorters))
    (dolist (case sort-cases)
      (let* ((subject (car sorter))
             (input (fresh-vector (sort-case-standard-input case)))
             (output (funcall (cdr sorter) input)))
        (check-sorted-output subject (sort-case-name case) output
                             (sort-case-standard-output case)
                             (sort-case-standard-input case))
        (is (not (eq output input))
            "~A should return a different container for ~A"
            subject (sort-case-name case))
        (is (equalp input (fresh-vector (sort-case-standard-input case)))
            "~A should not alter the input for ~A"
            subject (sort-case-name case))))))

(test absent-input-returns-absent
  (dolist (sorter (append (mutable-sorters) (copying-sorters)))
    (let ((subject (car sorter)))
      (is (null (funcall (cdr sorter) nil))
          "~A should return absent for absent input" subject)
      (dolist (items absent-distinct-inputs)
        (is (not (null (funcall (cdr sorter) (fresh-vector items))))
            "~A should distinguish absent from present ~S" subject items)))))

(defun max-heap-p (arr n)
  (loop for parent from 0 below n
        for left = (+ (* 2 parent) 1)
        for right = (+ (* 2 parent) 2)
        always (and (or (>= left n) (>= (aref arr parent) (aref arr left)))
                    (or (>= right n) (>= (aref arr parent) (aref arr right))))))

(defun suffix-ordered-above-prefix-p (arr n)
  (let ((prefix (coerce (subseq arr 0 n) 'list))
        (suffix (coerce (subseq arr n) 'list)))
    (and (equal suffix (sort (copy-list suffix) #'<))
         (or (null prefix) (null suffix)
             (<= (reduce #'max prefix) (reduce #'min suffix))))))

(test heap-invariants-after-build-and-each-extraction
  (dolist (items heap-inputs)
    (let* ((arr (fresh-vector items))
           (size (length arr)))
      (efficient-sort::heap-build arr)
      (is (frequencies-equal-p (coerce arr 'list) items)
          "heap-build should preserve the frequencies of ~S" items)
      (is (max-heap-p arr size)
          "heap-build should leave parents >= children for ~S, got ~S"
          items arr)
      (loop for end from (1- size) downto 1
            do (rotatef (aref arr 0) (aref arr end))
               (efficient-sort::sift-down arr end 0)
               (is (max-heap-p arr end)
                   "sift-down should leave parents >= children in the prefix of size ~D for ~S, got ~S"
                   end items arr)
               (is (suffix-ordered-above-prefix-p arr end)
                   "extraction should keep a sorted suffix >= the prefix of size ~D for ~S, got ~S"
                   end items arr))
      (is (equalp arr (fresh-vector (sort (copy-list items) #'<)))
          "heap extraction should sort ~S, got ~S" items arr))))

(defun node-field (accessor node)
  "Read a node field; a missing node yields NIL so failures stay assertions."
  (and (typep node 'efficient-sort::red-black-node)
       (funcall accessor node)))

(defun node-key (node) (node-field #'efficient-sort::red-black-node-key node))
(defun node-count (node) (node-field #'efficient-sort::red-black-node-count node))
(defun node-color (node) (node-field #'efficient-sort::red-black-node-color node))
(defun node-left (node) (node-field #'efficient-sort::red-black-node-left node))
(defun node-right (node) (node-field #'efficient-sort::red-black-node-right node))

(defun red-p (node)
  (and node (eq (node-color node) :red)))

(defun tree-problems (root insertions)
  "Return a list of violated invariants of the tree ROOT after INSERTIONS."
  (let ((problems '())
        (total 0))
    (labels ((walk (node low high)
               ;; Returns the black height; LOW and HIGH are ancestor bounds.
               (if (null node)
                   1
                   (let ((key (node-key node)))
                     (when (or (and low (<= key low)) (and high (>= key high)))
                       (push :bst-order problems))
                     (unless (and (integerp (node-count node)) (plusp (node-count node)))
                       (push :count-not-positive problems))
                     (incf total (node-count node))
                     (when (red-p (node-right node))
                       (push :red-right-link problems))
                     (when (and (red-p node)
                                (or (red-p (node-left node)) (red-p (node-right node))))
                       (push :red-red problems))
                     (let ((left-height (walk (node-left node) low key))
                           (right-height (walk (node-right node) key high)))
                       (unless (= left-height right-height)
                         (push :black-height problems))
                       (+ left-height (if (red-p node) 0 1)))))))
      (when (red-p root)
        (push :red-root problems))
      (walk root nil nil)
      (unless (= total insertions)
        (push :count-sum problems)))
    (remove-duplicates problems)))

(defun insert-completely (root value)
  (let ((new-root (efficient-sort::llrb-insert root value)))
    (when (typep new-root 'efficient-sort::red-black-node)
      (setf (efficient-sort::red-black-node-color new-root) :black))
    new-root))

(defun in-order-items (root)
  (let ((result (make-array 0 :adjustable t :fill-pointer 0)))
    (efficient-sort::append-in-order root result)
    (coerce result 'list)))

(test red-black-invariants-after-each-insertion
  (dolist (items tree-insertion-inputs)
    (let ((root nil))
      (loop for value in items
            for inserted from 1
            do (setf root (insert-completely root value))
               (is (null (tree-problems root inserted))
                   "llrb-insert should keep the tree valid after inserting ~S of ~S, violated ~S"
                   value items (tree-problems root inserted)))
      (is (equal (in-order-items root) (sort (copy-list items) #'<))
          "append-in-order should emit the counted keys of ~S in order" items))))

(test red-black-reference-shapes
  (let ((root (insert-completely (insert-completely nil 1) 2)))
    (is (and (eql (node-key root) 2) (eq (node-color root) :black)
             (node-left root) (eql (node-key (node-left root)) 1)
             (eq (node-color (node-left root)) :red)
             (null (node-right root)))
        "inserting [1, 2] should rotate left to a black 2 with a red left 1"))
  (dolist (items '((3 2 1) (3 1 2)))
    (let ((root nil))
      (dolist (value items)
        (setf root (insert-completely root value)))
      (is (and (eql (node-key root) 2)
               (node-left root) (node-right root)
               (eql (node-key (node-left root)) 1)
               (eql (node-key (node-right root)) 3)
               (not (red-p (node-left root)))
               (not (red-p (node-right root))))
          "inserting ~S should balance into a black 2 with children 1 and 3" items)))
  (let ((root nil))
    (dolist (value '(2 2 1 3 2))
      (setf root (insert-completely root value)))
    (is (eql (node-count root) 3)
        "inserting [2, 2, 1, 3, 2] should count three occurrences of 2 in the root")))

(defun run-tests ()
  (run! 'efficient-sort-suite))
