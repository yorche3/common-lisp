(uiop:define-package distributed-sort
  (:use #:cl)
  (:export #:counting-sort
           #:radix-sort
           #:bucket-sort
           #:shell-sort))
(in-package #:distributed-sort)

(defun maximum (arr)
  "Return the maximum of a nonempty vector."
  ;; Start with (aref arr 0). Scan indices 1 below (length arr), keeping
  ;; the greater value, and return the maximum.
  (let ((max-value (aref arr 0)))
    (loop for i from 1 below (length arr)
          when (> (aref arr i) max-value)
            do (setf max-value (aref arr i)))
    max-value))

(defun insertion-sort (bucket)
  "Sort a bucket vector in place by stable insertion."
  ;; For each index i from 1 below (length bucket), save (aref bucket i).
  ;; Shift larger predecessors right with (setf (aref ...)); insert the
  ;; saved value in the resulting position. Do not shift equal values.
  ;; Return bucket.
  (loop for i from 1 below (length bucket)
        do (let ((key (aref bucket i))
                 (j i))
             (loop while (and (> j 0) (> (aref bucket (1- j)) key))
                   do (setf (aref bucket j) (aref bucket (1- j))
                            j (1- j)))
             (setf (aref bucket j) key)))
  bucket)

(defun bucket-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  ;; Return NIL for absent input; return arr when (length arr) <= 1.
  ;; Find (maximum arr); create n distinct empty adjustable vectors with
  ;; fill pointers. For each value, use
  ;; (floor (* value n) (1+ max-value)) to choose a bucket and append it
  ;; with vector-push-extend.
  ;; Call insertion-sort on each bucket, then copy its values in bucket
  ;; order into arr with (setf (aref ...)). Return arr.
  (if (null arr)
      nil
      (let ((n (length arr)))
        (if (<= n 1)
            arr
            (let ((max-value (maximum arr))
                  (buckets (make-array n)))
              (dotimes (i n)
                (setf (aref buckets i)
                      (make-array 0 :adjustable t :fill-pointer 0)))
              (do ((i 0 (1+ i)))
                  ((>= i n))
                (vector-push-extend
                 (aref arr i)
                 (aref buckets (floor (* (aref arr i) n) (1+ max-value)))))
              (dotimes (i n)
                (insertion-sort (aref buckets i)))
              (let ((index 0))
                (dotimes (i n)
                  (dotimes (j (length (aref buckets i)))
                    (setf (aref arr index) (aref (aref buckets i) j))
                    (incf index))))
              arr)))))

(defun shell-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  ;; Return NIL for absent input. Set gap to (floor (length arr) 2).
  ;; For each i from gap below (length arr), save (aref arr i), shift
  ;; larger predecessors separated by gap to the right, and insert the key.
  ;; Repeatedly halve gap with floor until zero; return the modified arr.
  (if (null arr)
      nil
      (let ((n (length arr)))
        (if (<= n 1)
            arr
            (let ((gap (floor n 2)))
              (loop while (> gap 0)
                    do (loop for i from gap below n
                             do (let ((key (aref arr i))
                                      (j i))
                                  (loop while (and (>= j gap)
                                                   (> (aref arr (- j gap)) key))
                                        do (setf (aref arr j) (aref arr (- j gap))
                                                 j (- j gap)))
                                  (setf (aref arr j) key)))
                    do (setf gap (floor gap 2)))
              arr)))))

(defun counting-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  ;; Return NIL for absent input; return arr when (length arr) <= 1.
  ;; Find (maximum arr), create (1+ max-value) zero counts and an output
  ;; vector of (length arr) elements. Count values and accumulate counts.
  ;; Traverse arr from right to left, decrement each value's count, and use
  ;; that position to place the value in output, preserving equal-value order.
  ;; Copy output into arr with (setf (aref ...)) and return arr.
  (if (null arr)
      nil
      (let ((n (length arr)))
        (if (<= n 1)
            arr
            (let* ((max-value (maximum arr))
                   (counts (make-array (1+ max-value) :initial-element 0))
                   (output (make-array n)))
              (dotimes (i n)
                (incf (aref counts (aref arr i))))
              (loop for i from 1 below (length counts)
                    do (incf (aref counts i) (aref counts (1- i))))
              (loop for i downfrom (1- n) to 0
                    do (setf (aref output (1- (aref counts (aref arr i))))
                             (aref arr i))
                       (decf (aref counts (aref arr i))))
              (dotimes (i n)
                (setf (aref arr i) (aref output i)))
              arr)))))

(defun counting-sort-by-digit (arr exp)
  "Stably sort a vector by its decimal digit at EXP."
  ;; Create ten zero counts and an output vector of (length arr) elements.
  ;; For each value, count digit (mod (floor value exp) 10); accumulate
  ;; counts from digit 1 through 9.
  ;; Traverse arr from right to left, decrement the count for each digit,
  ;; and place the value at that position in output.
  ;; Copy output into arr with (setf (aref ...)) and return arr.
  (let* ((n (length arr))
         (counts (make-array 10 :initial-element 0))
         (output (make-array n)))
    (dotimes (i n)
      (incf (aref counts (mod (floor (aref arr i) exp) 10))))
    (loop for i from 1 below (length counts)
          do (incf (aref counts i) (aref counts (1- i))))
    (loop for i downfrom (1- n) to 0
          do (setf (aref output (1- (aref counts (mod (floor (aref arr i) exp) 10))))
                   (aref arr i))
             (decf (aref counts (mod (floor (aref arr i) exp) 10))))
    (dotimes (i n)
      (setf (aref arr i) (aref output i)))
    arr))

(defun radix-sort (arr)
  "Sort a vector of non-negative integers, or return NIL for absent input."
  ;; Return NIL for absent input; return arr when (length arr) <= 1.
  ;; Find (maximum arr), then set exp to 1.
  ;; While (floor max-value exp) is positive, call counting-sort-by-digit
  ;; on arr and exp, then multiply exp by 10. Return arr after all passes.
  (if (null arr)
      nil
      (let ((n (length arr)))
        (if (<= n 1)
            arr
            (let ((max-value (maximum arr))
                  (exp 1))
              (loop while (plusp (floor max-value exp))
                    do (counting-sort-by-digit arr exp)
                       (setf exp (* exp 10)))
              arr)))))

