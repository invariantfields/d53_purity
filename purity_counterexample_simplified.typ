// A Three-Level Absolutely PPT State Purer than Every Two-Level One (simplified and extended version)
//
//   typst compile purity_counterexample_simplified.typ
//
// Needs Typst 0.14 or later. The first run downloads the Symbolica package, which is free inside Typst.
// eq(...) and shown(...) print a formula and check it exactly while the file compiles.
// A wrong formula stops the build, and the message names the failed check.

#import "@preview/symbolica:0.1.0" as sym

// ---------- exact checks ------------------------------------------------------------------------
#let ex(e) = if type(e) == bytes { e } else if type(e) == int { sym.atom(e) } else {
  // The parser ignores subscripts, primes and accents (it reads x_1 and x' as x), so refuse them.
  assert(repr(e).match(regex("\\b(b|bl|br|tl|tr): |accent\\(|styled\\(")) == none, message: "not allowed in a checked formula: " + repr(e))
  sym.math(e)
}
// at(e, (x, a), (y, b)): replace x by a, then y by b
#let at(e, ..rules) = rules.pos().fold(ex(e), (acc, r) => sym.replace(acc, ex(r.at(0)), ex(r.at(1))))
#let normal(e) = sym.canonical(sym.together(ex(e)))
#let check(ok, what) = { assert(ok, message: "check failed: " + what); counter("checks").step() }
#let same(a, b, what) = check(normal(sym.sub(ex(a), ex(b))) == "0", what)
#let positive(e, what) = check(normal(e).match(regex("^[1-9][0-9]*(/[0-9]+)?$")) != none, what)
// positive-from(p, n, 40): in p(40 + x) no coefficient is negative, and p(40) > 0
#let positive-from(p, var, start, what) = {
  let shifted = sym.canonical(sym.expand(at(p, (var, sym.add(start, $x$)))))
  check(shifted.match(regex("^[0-9x^*+]+$")) != none, what)
  positive(at(p, (var, start)), what)
}
// shown(a, b, what, ..rules) prints a and checks a = b after the replacements; eq prints "a = b"
#let shown(a, b, what, ..rules) = { a.body; same(at(a, ..rules), at(b, ..rules), what) }
#let eq(a, b, what, ..rules) = { a.body; $=$.body; shown(b, a, what, ..rules) }

// ---------- layout ------------------------------------------------------------------------------
#let accent = rgb("#1d43c4")
#set document(title: "A Three-Level Absolutely PPT State Purer than Every Two-Level One (simplified and extended version)")
#set page(paper: "a4", margin: (x: 2.5cm, y: 1.6cm), numbering: "1")
#set text(font: "New Computer Modern", size: 10pt)
#set par(justify: true)
#set heading(numbering: "1")
#show heading: set text(fill: accent, size: 12.5pt)
#show heading: set block(above: 1.3em, below: 0.7em)
// do not break short formulas in the text across lines
#show math.equation.where(block: false): it => context if measure(it).width < 3.2cm { box(it) } else { it }
#let numbered(body) = math.equation(block: true, numbering: "(1)", body)
#show ref: it => {
  let el = it.element
  if el != none and el.func() == math.equation {
    link(el.location(), numbering("(1)", ..counter(math.equation).at(el.location())))
  } else { it }
}
#let result(name, body) = block(width: 100%, above: 1em, below: 0.8em, [*#name.* #emph(body)])
#let proof(body) = block(width: 100%, above: 0.8em, below: 1em, [_Proof._ #body #h(1em) #box(width: 1fr, align(right, $square$))])
#let sci(x, digits) = {
  let e = calc.floor(calc.log(calc.abs(x)))
  let m = str(calc.round(x / calc.pow(10.0, e), digits: digits))
  if not m.contains(".") { m += "." }
  while m.len() < digits + 2 { m += "0" }
  $#m times 10^#e$
}

// ---------- formulas that are used more than once -------------------------------------------------
#let two = $(N + 8) / (N + 2)^2$ // P_two(d)
#let gap = $(4 (N - 1)) / (N (N + 2)^2)$ // P_two(d) - 1/N
#let F = $tau - (12 sigma) / (N + 2) - ((N + 8) sigma^2) / (N + 2)^2$
#let g = $(d^2 (d (d - 51) - 54) - 48 d - 16) r^2 beta - 12 d^2 (d - 1) (d + 2) beta^3 - 12 r h$
#let quadratic = $(d^2 + 2) r^2 - (2 d^3 + 3 d^2) r beta + d^2 (d + 1) (d + 2) beta^2$
#let p = $1 - (beta e) / n - n / W$
#let q = $(beta e) / (n - 1) + n / W$
#let margin = $4 p q - beta^2 e (1 - e / L)$
// Theorem 3(d): F for beta = t/d up to O(1/d^2), and the next term for t = 1
#let expansion = $t^2 / 4 - (2 t (t + 6)) / ((2 - t) d)$
#let next = $203 / (4 d^2)$
// sigma and tau for one weight 2 - alpha and k weights beta
#let weights(k) = (($tau$, $kappa beta^2 - 4 alpha + alpha^2$), ($sigma$, $kappa beta - alpha$), ($kappa$, k))
// Theorem 3 in terms of beta and d
#let family = (
  ..weights($((d - 2) (d + 1)) / 2$), ($alpha$, $(2 (d - 2) beta^2) / c$),
  ($c$, $2 - (d - 3) beta$), ($r$, $2 - (d - 1) beta$), ($N$, $d^2$),
)
// Theorem 5 in terms of n = d - 2
#let rule = (
  ($p$, p), ($q$, q), ($L$, $(n (n - 1)) / 2$), ($W$, $alpha / beta^2$), ..weights($2 n + e$), ($N$, $(n + 2)^2$),
  ($alpha$, $2 / (n + 4)$), ($beta$, $1 / (n - 4)$), ($e$, $((n - 11) (n - 12)) / 2$),
)

#align(center)[
  #text(16pt, fill: accent)[A Three-Level Absolutely PPT State Purer than \ Every Two-Level One]
  #v(2pt)
  Simplified and extended version of the research note of November 26, 2026
]
#v(4pt)

#pad(x: 1.2cm)[
  #set text(size: 9.2pt)
  For equal local dimensions $d >= 3$, Conjecture~6.7 of [1] states that the maximal purity of an absolutely PPT (APPT) state on $CC^d times.o CC^d$ is $P_"two" (d) = (d^2 + 8) \/ (d^2 + 2)^2$. This value is attained by the two-level spectrum $(3, 1, dots, 1) \/ (d^2 + 2)$, where $k$-level means exactly $k$ distinct eigenvalues. We disprove the conjecture for every $d >= 42$ by constructing explicit three-level APPT spectra of larger purity. Since we also prove that every two-level APPT spectrum has purity at most $P_"two" (d)$, no APPT state of maximal purity has exactly two distinct eigenvalues when $d >= 42$. A one-parameter family yields a simpler counterexample for $d >= 53$, but contains none for $3 <= d <= 52$. For $d = 3, 4, 5$ the conjecture is true [3]; the case $6 <= d <= 41$ remains open.
]

= The criterion as a statement about weighted graphs

Let $N = d^2$, $D = d (d - 1) \/ 2$ and $T = d (d + 1) \/ 2$, so that $N = D + T$. A state $rho$ on $CC^d times.o CC^d$ is APPT if $U rho U^dagger$ has positive partial transpose for every unitary $U$. Since this property depends only on the spectrum $gamma$ of $rho$, we also call $gamma$ APPT. The purity of $rho$ is $"Tr" rho^2 = norm(gamma)^2$, where $norm(dot)$ is the Euclidean norm. Our reference value is the purity of $(3, 1, dots, 1) \/ (N + 2)$, which is
#numbered($ P_"two" (d) = #eq(two, $1 / N + #gap.body$, "(1)") . $) <two>
According to Conjecture~6.7 of [1], the maximal purity is attained on a certain polytope of APPT spectra, and by Corollary~6.4 of [1] the largest purity on this polytope is $P_"two" (d)$ for equal local dimensions $d >= 3$.

For a unit vector $v in RR^d$ with $v_i >= 0$ let $s(v)$ be the list of the $N$ numbers $v_i^2$ and $plus.minus v_i v_j$ with $i < j$, whose sum is $1$.

#result[Lemma~1 (Hildebrand [2])][
  Let $gamma_1 >= dots >= gamma_N$ be the eigenvalues of $rho$, and let $s_1 (v) <= dots <= s_N (v)$ be the entries of $s(v)$. Then $rho$ is APPT if and only if $sum_i gamma_i s_i (v) >= 0$ for every unit vector $v$ with $v_i >= 0$.
]
#proof[
  Let $Gamma$ denote the partial transpose. The state $rho$ is APPT if and only if $chevron.l psi|(U rho U^dagger)^Gamma|psi chevron.r = "Tr"(U rho U^dagger X) >= 0$ for all unitaries $U$ and all unit vectors $psi$, where $X = (|psi chevron.r chevron.l psi|)^Gamma$. If $psi$ has Schmidt coefficients $v_1, dots, v_d$, then $X = sum_(i, j) v_i v_j |i j chevron.r chevron.l j i|$ up to local unitaries, which can be absorbed into $U$. This operator has the eigenvalue $v_i^2$ on $|i i chevron.r$ and the eigenvalues $plus.minus v_i v_j$ on the span of $|i j chevron.r$ and $|j i chevron.r$, so its spectrum is $s(v)$. By von Neumann's trace inequality the minimum of $"Tr"(U rho U^dagger X)$ over $U$ is $sum_i gamma_i s_i (v)$.
]

In Sections~2 and 3 the $T$ smallest eigenvalues are equal. For $y in RR^D$ with $y_j >= 0$ put $S = sum_j y_j$, $Q = sum_j y_j^2$ and
$ gamma(y) = 1 / (N + S) (1 + y_1, dots, 1 + y_D, underbrace(1\, dots\, 1, T)) . $
A _placement_ $A$ of $y$ is an assignment of the weights $y_1, dots, y_D$ to the $D$ edges of the complete graph on $d$ vertices, one weight to each edge. We also write $A$ for the symmetric matrix with $A_(i i) = 0$ and $A_(i j)$ the weight of the edge ${i, j}$, and $lambda_max (A)$ for its largest eigenvalue.

#result[Lemma~2][
  (a) $gamma(y)$ is APPT if and only if $lambda_max (A) <= 2$ for every placement $A$ of $y$. \
  (b) If $gamma(y)$ is APPT and $lambda_max (A) = 2$ for some placement $A$ of $y$, then $gamma(y)$ lies on the boundary of the set of APPT spectra, relative to the probability simplex. \
  (c) With $sigma = S - 2$ and $tau = Q - 4$ we have
  #numbered($ norm(gamma(y))^2 - P_"two" (d) = F / (N + S)^2 , quad F = #shown(F, $(N + S)^2 ((N + 2 S + Q) / (N + S)^2 - (N + 8) / (N + 2)^2)$, "Lemma 2(c)", ($sigma$, $S - 2$), ($tau$, $Q - 4$)) . $) <gain>
]
#proof[
  (a) The $D$ smallest entries of $s(v)$ are the numbers $-v_i v_j$. In Lemma~1 they are multiplied by the $D$ largest eigenvalues $(1 + y_j) \/ (N + S)$, and by the rearrangement inequality the sorted pairing gives the smallest sum. Hence
  $ (N + S) sum_i gamma_i s_i (v) = sum_i v_i^2 + sum_(i<j) v_i v_j - max_A sum_(i<j) (1 + A_(i j)) v_i v_j = 1 - max_A 1/2 v^top A v . $
  Since $A$ has no negative entries, the maximum of $v^top A v$ over unit vectors $v$ with $v_i >= 0$ is $lambda_max (A)$. \
  (b) For $epsilon > 0$ the matrix $(1 + epsilon) A$ is a placement of $(1 + epsilon) y$ with largest eigenvalue above $2$. Hence $gamma((1 + epsilon) y)$ is not APPT, and it converges to $gamma(y)$ as $epsilon -> 0$. \
  (c) The purity of $gamma(y)$ is $(N + 2 S + Q) \/ (N + S)^2$.
]
For $y = (2, 0, dots, 0)$ every placement has $lambda_max (A) = 2$, and $sigma = tau = 0$. Hence $(3, 1, dots, 1) \/ (N + 2)$ is APPT and lies on the boundary.

= A one-parameter family

#result[Theorem~3][
  Let $d >= 3$ and $0 < beta <= 2 \/ (d - 1)$. Let $gamma_beta$ be the spectrum with one eigenvalue $3 - alpha$, $D - 1$ eigenvalues $1 + beta$ and $T$ eigenvalues $1$, divided by their sum, where
  #numbered($ alpha = #shown($(2 (d - 2) beta^2) / (2 - (d - 3) beta)$, $alpha$, "Theorem 3, definition of alpha", ..family) . $) <family>
  (a) $gamma_beta$ is APPT, and it lies on the boundary of the set of APPT spectra. \
  (b) If $d >= 53$ and $beta = 1\/d$, so that $alpha = 2(d - 2) \/ (d (d + 3))$, then the purity of $gamma_beta$ is larger than $P_"two" (d)$. \
  (c) If $3 <= d <= 52$, then the purity of every $gamma_beta$ is smaller than $P_"two" (d)$. \
  (d) If $beta = t \/ d$ with fixed $t in (0, 2)$ and $d -> infinity$, then $norm(gamma_beta)^2 - P_"two" (d) tilde t^2 \/ (4 N^2)$ and $P_"two" (d) - 1\/N tilde 4 \/ N^2$. Consequently, the quotient of these two differences tends to $t^2 \/ 16$, which is $1 \/ 16$ for $beta = 1\/d$.
]
#same(at($alpha$, ..family, ($beta$, $1 / d$)), $(2 (d - 2)) / (d (d + 3))$, "Theorem 3(b), alpha at beta = 1/d")
#proof[
  Put $r = 2 - (d - 1) beta >= 0$ and $c = 2 - (d - 3) beta = r + 2 beta > 0$, so that $alpha c = 2 (d - 2) beta^2$. \
  (a) We have $#eq($(2 - alpha - beta) c$, $r (2 + beta)$, "Theorem 3(a), order", ..family) >= 0$, so $2 - alpha >= beta > 0$. All placements of $y = (2 - alpha, beta, dots, beta)$ agree up to the numbering of the vertices. Take the one with $2 - alpha$ on the edge ${1, 2}$, and let $u = (c, c, 2 beta, dots, 2 beta)$. Then $A u = 2 u$, because
  $ #eq($(2 - alpha) c + (d - 2) beta (2 beta)$, $2 c$, "Theorem 3(a), first eigenvector equation", ..family) quad "and" quad #eq($2 beta c + (d - 3) beta (2 beta)$, $4 beta$, "Theorem 3(a), second eigenvector equation", ..family) . $
  If an eigenvector of a symmetric matrix without negative entries has only positive entries, then it belongs to the largest eigenvalue (Perron--Frobenius). Hence $lambda_max (A) = 2$, and Lemma~2 gives the claim.

  (b), (c) Here $sigma = (D - 1) beta - alpha$ and $tau = (D - 1) beta^2 - 4 alpha + alpha^2$, and @gain becomes
  $ F &= #shown($(beta (d - 2) (d + 1) g) / (4 (d^2 + 2)^2 c^2)$, F, "Theorem 3, excess", ($g$, g), ($h$, quadratic), ..family), \
    g &= #g.body, \
    h &= #quadratic.body . $
  Thus $norm(gamma_beta)^2 - P_"two" (d)$ has the sign of $g$. For $beta = 1\/d$,
  $ #eq($d^3 g$, $(d + 1)^2 (d^2 (d (d - 51) - 66) - 72 d - 40) + 12 d^2 (d + 3)$, "Theorem 3(b)", ($g$, g), ($h$, quadratic), ..family, ($beta$, $1 / d$)) . $
  If $d >= 53$, then $d (d - 51) >= 106$, so $g > 0$, which proves (b). For (c), the quadratic form $h$ in $r$ and $beta$ is positive, because its discriminant is
  $ #eq($(2 d^3 + 3 d^2)^2 - 4 (d^2 + 2) d^2 (d + 1) (d + 2)$, $-d^2 (7 d^2 + 24 d + 16)$, "Theorem 3(c), discriminant") < 0 . $
  If $3 <= d <= 52$, then $d (d - 51) <= 52$. Thus no term of $g$ is positive and the second one is negative, so $g < 0$.

  // the limit of e for beta = t/d and d = 1/x -> infinity
  #let limit(e, ..rules) = at(sym.together(at(e, ..rules, ..family, ($beta$, $t / d$), ($d$, $1 / x$))), ($x$, $0$))
  (d) For $beta = t \/ d$ we get from @gain
  #numbered($ F = #expansion.body + O(1 / d^2) , $) <expansion>
  #same(limit($d (f - s)$, ($f$, F), ($s$, expansion)), 0, "Theorem 3(d), expansion")
  #same(at(limit($d^2 (f - s - u)$, ($f$, F), ($s$, expansion), ($u$, next)), ($t$, 1)), 0, "Theorem 3(d), next term for t = 1")
  and $S \/ N -> 0$. The first statement therefore follows from @gain, and the second from @two.
]

*Mechanism.* The weight $2$ on the edge ${1, 2}$ alone gives a matrix whose top eigenvector lives on two vertices. The weight $beta$ on all other edges gives a matrix whose top eigenvector is almost the all-ones vector, spread over all $d$ vertices. For large $d$ these two vectors are almost orthogonal, so the two matrices can be added without creating an eigenvalue above $2$, provided that the weight on ${1, 2}$ is lowered by a small $alpha$. In @expansion, the term $t^2 \/ 4$ is the gain from the many eigenvalues $1 + beta$, and the next term is the loss. To this order, the gain exceeds the loss if $d > 8 (t + 6) \/ (t (2 - t))$. This lower bound on $d$ attains its minimum, about $56$, for $t$ close to $1$, which motivates the choice $beta = 1\/d$. (For $t = 1$ the term after that in @expansion is $#next.body$, which lowers the bound to the $53$ of Theorem~3.) For fixed $d$ and sufficiently small $beta$ the loss always dominates, because @gain gives #box($F = -12 (D - 1) beta \/ (N + 2)$) to first order in $beta$. Consequently, no member of the family close to $(3, 1, dots, 1) \/ (N + 2)$ exceeds $P_"two" (d)$.

= Every dimension $d >= 42$

Let $n = d - 2$ and $L = n (n - 1) \/ 2$, the number of edges inside ${3, dots, d}$. In Theorem~3 all edges except ${1, 2}$ have the weight $beta$. Suppose instead that only $e$ of the $L$ edges inside ${3, dots, d}$ have it. For vectors with $v_1 = v_2$ and $v_3 = dots = v_d$, Lemma~2 then requires $alpha >= n beta^2 \/ (1 - beta e \/ n)$. The right side is convex in $e$ and equals @family for $e = L$. The required $alpha$ thus grows fastest at the last edges, which suggests assigning weight $0$ to some of them.
#same(at($(n beta^2) / (1 - (beta e) / n)$, ($e$, $(n (n - 1)) / 2$), ($n$, $d - 2$)), at($alpha$, ..family), "Section 3, the bound for e = L")

#result[Proposition~4][
  Let $d >= 4$, let $e <= L$ be an integer, let $alpha, beta > 0$, and put $W = alpha \/ beta^2$ and
  $ p = #p.body , quad q = #q.body . $
  If $p > 0$, $#margin.body >= 0$ and $e >= 2 beta W^2$, then $gamma(y)$ is APPT for $y = (2 - alpha, beta, dots, beta, 0, dots, 0)$ with $2 n + e$ entries $beta$.
]
#proof[
  If $2 - alpha$ is on ${1, 2}$ and $beta$ is on all edges between ${1, 2}$ and ${3, dots, d}$, then the minimum of $norm(v)^2 - 1/2 v^top A v$ over $v_1$ and $v_2$ is $norm(z)^2 - beta C - t^2 \/ W$, with $z = (v_3, dots, v_d)$ and with $t$ and $C$ as in Step~1. Step~1 shows that this is not negative, and Steps~2 to 4 reduce the other placements to it. Since $p > 0$, we have $n < W$ and $beta e < n$. With $2 beta W^2 <= e <= L$ this gives $alpha = beta^2 W <= beta e \/ (2 W) < 1\/2$ and $beta <= e \/ (2 W^2) < 1\/4$, so $2 - alpha > beta$.

  _Step 1: an inequality._ Let $z in RR^n$ have non-negative entries, let $t = sum_i z_i$, and let $C$ be a sum of $e$ products $z_i z_j$ over different pairs $i < j$. We claim that
  #numbered($ norm(z)^2 - beta C >= t^2 / W . $) <step>
  We may assume $norm(z) = 1$. Put $x = (1 - t^2 \/ n)^(1\/2) in [0, 1]$. All $L$ products $z_i z_j$ together have the mean $mu = (t^2 - 1) \/ (2 L)$, and since $sum_i z_i^4 >= 1 \/ n$,
  $ sum_(i<j) (z_i z_j - mu)^2 = 1/2 (1 - sum_i z_i^4) - L mu^2 <= #eq($1 / 2 (1 - 1 / n) - L mu^2$, $((n - t^2) (n - 2 + t^2)) / (2 n (n - 1))$, "Step 1, variance", ($mu$, $(t^2 - 1) / (2 L)$), ($L$, $(n (n - 1)) / 2$)) <= x^2 . $
  Let $chi_(i j) = 1$ for the $e$ pairs in $C$ and $chi_(i j) = 0$ for the others. Cauchy--Schwarz for $C - e mu = sum_(i<j) (chi_(i j) - e \/ L)(z_i z_j - mu)$ gives $C - e mu <= x (e (1 - e \/ L))^(1\/2)$. Together with
  $ #eq($1 - beta e mu - t^2 / W$, $p + q x^2$, "Step 1, mean", ($p$, p), ($q$, q), ($mu$, $(t^2 - 1) / (n (n - 1))$), ($t^2$, $n (1 - x^2)$)) $
  this gives $1 - beta C - t^2 \/ W >= p - beta (e (1 - e \/ L))^(1\/2) x + q x^2$. This is non-negative for all $x$, because $p, q > 0$ and $4 p q >= beta^2 e (1 - e \/ L)$.

  _Step 2: the worst placement._ By Lemma~2 we need $norm(v)^2 >= 1/2 v^top A v$ for every placement $A$ and every $v$ without negative entries. We number the vertices such that $v_1 >= dots >= v_d$. For a given $v$ the right side is largest if $2 - alpha$ is on ${1, 2}$, because $2 - alpha > beta$, and $beta$ is on a set $K$ of $2 n + e$ other edges with the largest products $v_i v_j$. If $i < j$, $i' < j'$, $i' <= i$ and $j' <= j$, then $v_(i') v_(j') >= v_i v_j$. Hence we can choose $K$ such that ${i, j} in K$ implies ${i', j'} in K$ for all such ${i', j'} != {1, 2}$. Then the vertices $i >= 3$ with ${2, i} in.not K$ are the last $m$ vertices, for some $m >= 0$. If ${i', i} in K$ with $3 <= i' < i$, then ${2, i} in K$, so $i <= d - m$. Hence $K$ consists of the $2 (n - m)$ edges between ${1, 2}$ and ${3, dots, d - m}$, of at most $m$ edges ${1, i}$ with $i > d - m$, and of $E$ edges inside ${3, dots, d - m}$. Since $K$ has $2 n + e$ edges, $e <= E <= e + 2 m$.

  _Step 3: the vertices $1$ and $2$._ Write $a = v_1$, $b = v_2$, $w = (v_3, dots, v_(d - m))$ and $s = sum_i w_i$, and let $R$ be the sum of the $E$ products $v_i v_j$ inside ${3, dots, d - m}$. For $i > d - m$ we use $v_i^2 - beta a v_i >= -beta^2 a^2 \/ 4$ if ${1, i} in K$, and $v_i^2 >= 0$ otherwise. With $delta = m beta^2 \/ 4$ and $a^2 <= a^2 + b^2$ we get
  $ norm(v)^2 - 1/2 v^top A v >= (1 - delta) (a^2 + b^2) - (2 - alpha) a b - beta (a + b) s + norm(w)^2 - beta R . $
  Since $m <= n < W$, we have $4 delta < alpha < 1\/2$. Therefore
  $ #eq($(1 - delta) (a^2 + b^2) - (2 - alpha) a b$, $(alpha - 2 delta) / 4 (a + b)^2 + (1 - alpha / 4 - delta / 2) (a - b)^2$, "Step 3, the pair (a, b)") >= (alpha - 2 delta) / 4 (a + b)^2 , $
  and minimizing over $a + b$ gives
  $ norm(v)^2 - 1/2 v^top A v >= norm(w)^2 - beta R - (beta^2 s^2) / (alpha - 2 delta) = norm(w)^2 - beta R - #shown($(2 s^2) / (2 W - m)$, $(beta^2 s^2) / (alpha - 2 delta)$, "Step 3, minimum over a + b", ($delta$, $(m beta^2) / 4$), ($alpha$, $W beta^2$)) . $

  _Step 4: comparison with Step~1._ Apply @step to $z = (w, eta, dots, eta) in RR^n$ with $m$ entries $eta = s \/ (W - m)$, and let $C$ be the sum of the $e$ largest products in $R$. Since $C >= (e \/ E) R$, we get
  $ norm(w)^2 - beta e / E R >= #eq($(s + m eta)^2 / W - m eta^2$, $s^2 / (W - m)$, "Step 4, added entries", ($eta$, $s / (W - m)$)) . $
  Moreover $R <= s^2 \/ 2$, and $1 - e \/ E <= 2 m \/ e <= m \/ (beta W^2)$ because $e <= E <= e + 2 m$ and $e >= 2 beta W^2$. Hence
  $ norm(w)^2 - beta R - (2 s^2) / (2 W - m) >= #eq($s^2 (1 / (W - m) - 2 / (2 W - m) - m / (2 W^2))$, $s^2 (m / ((W - m) (2 W - m)) - m / (2 W^2))$, "Step 4, difference") >= 0 . $
  With Step~3 this gives $norm(v)^2 >= 1/2 v^top A v$.
]

The parameters in the following theorem were found by a numerical search.

#result[Theorem~5][
  Let $d >= 42$. The spectrum with one eigenvalue $3 - alpha$, $k$ eigenvalues $1 + beta$ and all others $1$, divided by their sum, where
  #let in-d(formula, symbol) = shown(formula, symbol, "Theorem 5, the rule in terms of d", ..rule, ($n$, $d - 2$))
  $ alpha = #in-d($2 / (d + 2)$, $alpha$), quad beta = #in-d($1 / (d - 6)$, $beta$), quad k = #in-d($2 (d - 2) + ((d - 13) (d - 14)) / 2$, $kappa$), $
  is APPT, and its purity is larger than $P_"two" (d)$. In particular, Conjecture~6.7 of [1] fails for equal local dimensions $d >= 42$.
]
#let numerators = (
  $3 n^5 - 145 n^4 + 1506 n^3 - 21032 n^2 + 100320 n - 139392$,
  $n^8 - 36 n^7 - 197 n^6 + 1508 n^5 + 10268 n^4 + 19976 n^3 - 19360 n^2 - 722560 n - 2210304$,
)
#proof[
  In terms of $n = d - 2 >= 40$ we have $alpha = 2 \/ (n + 4)$, $beta = 1 \/ (n - 4)$ and $k = 2 n + e$ with the integer $e = (n - 11)(n - 12) \/ 2 <= L$. A direct computation gives
  #let over(i, denominator) = $(#numerators.at(i).body) / (#denominator.body)$
  $ #margin.body = #shown(over(0, $n (n - 1) (n - 4)^4$), margin, "Theorem 5, 4pq", ..rule) , $
  $ F = #shown(over(1, $4 (n - 4)^2 (n + 4)^2 (N + 2)^2$), F, "Theorem 5, F", ..rule) . $
  #for (i, poly) in numerators.enumerate() { positive-from(poly, $n$, 40, "Theorem 5, numerator " + str(i + 1) + " is positive for n >= 40") }
  Written as polynomials in $n - 40$, both numerators have only positive coefficients, so both expressions are positive. Since $q > 0$, the first one also gives $p > 0$. Finally,
  $ #eq($2 beta W^2$, $(8 (n - 4)^3) / (n + 4)^2$, "Theorem 5, W", ..rule) < 8 (n - 4) < e , quad "because" quad #eq($e - 8 (n - 4)$, $(n^2 - 39 n + 196) / 2$, "Theorem 5, e", ..rule) > 0 . $
  Hence Proposition~4 applies, and $F > 0$ in @gain.
]

= Two-level spectra

#result[Proposition~6][
  Let $d >= 3$. Every two-level APPT spectrum has purity at most $P_"two" (d)$, with equality only for $(3, 1, dots, 1) \/ (N + 2)$. Consequently, for $d >= 42$, by Theorem~5, no APPT state of maximal purity has exactly two distinct eigenvalues.
]
#proof[
  Let $lambda_1 > lambda_2$ be the two eigenvalues, let $k$ and $m = N - k$ be their multiplicities, and put $z = lambda_2 \/ (lambda_1 - lambda_2) >= 0$. From $k lambda_1 + m lambda_2 = 1$ we get $(lambda_1 - lambda_2)(k + N z) = 1$, so the purity is
  $ k lambda_1^2 + m lambda_2^2 = #shown($1 / N + (k m) / (N (k + N z)^2)$, $k ((1 + z) / (k + N z))^2 + m (z / (k + N z))^2$, "Proposition 6, purity", ($m$, $N - k$)) . $
  By @two it suffices to show that $k m \/ (k + N z)^2 <= 4 (N - 1) \/ (N + 2)^2$.

  Since the entries of $s(v)$ have sum $1$, Lemma~1 says that for every $v$ the $k$ smallest entries of $s(v)$ have a sum of at least $-z$, and the $m$ largest have a sum of at most $1 + z$. If $v$ has $r$ entries $1 \/ sqrt(r)$ and zeros otherwise, then $s(v)$ has $r (r + 1) \/ 2$ entries $1 \/ r$, $r (r - 1) \/ 2$ entries $-1 \/ r$, and zeros otherwise.

  _Case $k <= D$._ Take $r = ceil(sqrt(k)) + 1$, which is at most $d$ since $k <= D <= (d - 1)^2$. The $k$ smallest entries are not positive, and their sum is $-min(k \/ r, (r - 1) \/ 2) <= -sqrt(k) \/ 2$, because $sqrt(k) + 1 <= r <= 2 sqrt(k)$ for $k != 2$. (For $k >= 4$ we have $r < sqrt(k) + 2 <= 2 sqrt(k)$, and $k = 1, 3$ give $r = 2, 3$.) For $k = 2$ the vector $(sqrt(2), 1, 1, 0, dots, 0) \/ 2$ gives the same bound. Hence $z >= sqrt(k) \/ 2$ and
  $ (k m) / (k + N z)^2 <= (4 (N - k)) / (N + 2 sqrt(k))^2 <= (4 (N - 1)) / (N + 2)^2 , $
  with equality only for $k = 1$ and $z = 1\/2$, that is, for $(3, 1, dots, 1) \/ (N + 2)$.

  _Case $k > D$._ Let $u = sqrt(m)$ and take $r = ceil(u) <= d$. Since $m < T$, the $m$ largest entries are not negative, and their sum is $min(m \/ r, (r + 1) \/ 2) >= (u + 1) \/ 2$, because $u <= r <= 2 m \/ (u + 1)$ for $m != 2$. (For $m >= 6$ we have $u > 1 + sqrt(2)$, so $(u + 1)^2 < 2 m$ and $r < u + 1 < 2 m \/ (u + 1)$. For $m = 1$ we have $r = 1 = 2 m \/ (u + 1)$, and for $m = 3, 4, 5$ we have $r = 2, 2, 3$ and $2 m \/ (u + 1) approx 2.20, 2.67, 3.09$.) For $m = 2$ the vector $(cos pi / 8, sin pi / 8, 0, dots, 0)$ gives the same bound. Hence $z >= (u - 1) \/ 2$ and
  $ (4 (k + N z)^2) / (k m) >= #eq($(k (u + 1) + m (u - 1))^2 / (k m)$, $N - 4 + m + (2 N) / u + (k - m (u - 1))^2 / (k m)$, "Proposition 6, expansion", ($N$, $k + m$), ($m$, $u^2$)) >= N - 4 + 3 N^(2\/3) . $
  The last step is the AM--GM inequality for $m$, $N \/ u$ and $N \/ u$. Since $N >= 9$, the right side is larger than $N + 8$ and hence larger than $(N + 2)^2 \/ (N - 1) = N + 5 + 9 \/ (N - 1)$, which proves the claim with strict inequality.
]

#same($(N + 2)^2 / (N - 1)$, $N + 5 + 9 / (N - 1)$, "Proposition 6, comparison")

= Values and open cases

@values compares the states of Theorems~3 and 5 with $P_"two" (d)$.
// excess and relative excess, from the eigenvalues 3 - alpha (once), 1 + beta (kappa times) and 1 (otherwise)
#let numbers(dv, ..rules) = {
  let value(e, ..first) = sym.together(at(e, ..first, ..rules, ($d$, dv)))
  let excess = value($((3 - alpha)^2 + kappa (1 + beta)^2 + N - 1 - kappa) / (3 - alpha + kappa (1 + beta) + N - 1 - kappa)^2 - P$, ($P$, two))
  let checks = {
    same(excess, value($f / (N + 2 + sigma)^2$, ($f$, F)), "table, excess for d = " + str(dv))
    positive(excess, "table, sign of the excess for d = " + str(dv))
  }
  let relative = sym.together(sym.div(excess, value(gap)))
  (checks + sci(sym.evaluate(excess).re, 3), sci(sym.evaluate(relative).re, 2))
}
#let third(dv) = if dv < 53 { ([--], [--]) } else { numbers(dv, ..family, ($beta$, $1 / d$)) }
#let fifth(dv) = numbers(dv, ..rule, ($n$, $d - 2$))
#figure(
  table(
    columns: 6, align: center, stroke: none, inset: (x: 6.5pt, y: 3.5pt),
    table.hline(),
    [], [], table.cell(colspan: 2)[Theorem~3, $beta = 1 \/ d$], table.cell(colspan: 2)[Theorem~5],
    [$d$], [$P_"two" (d)$], [excess], [relative], [excess], [relative],
    table.hline(stroke: 0.5pt),
    ..(42, 43, 53, 60, 100).map(dv => ([#dv], sci((dv * dv + 8) / calc.pow(dv * dv + 2, 2), 4), ..third(dv), ..fifth(dv))).flatten(),
    table.hline(),
  ),
  caption: [The excess $norm(gamma)^2 - P_"two" (d)$, and this excess divided by $P_"two" (d) - 1\/N$, where $1\/N$ is the purity of the maximally mixed state. A dash means that the purity is below $P_"two" (d)$. The values are rounded from exact rational numbers.],
) <values>

For $d = 3, 4, 5$ and equal local dimensions the conjecture is true by Theorem~30 in version 2 of [3], whose exact certificates we have verified again. The case $6 <= d <= 41$ is open. For spectra with one eigenvalue $3 - alpha$, fewer than $D$ eigenvalues $1 + beta$ and all others $1$, the threshold $42$ appears to be optimal: a numerical scan for $4 <= d <= 41$ found no APPT spectrum of this form with purity larger than $P_"two" (d)$. This is numerical evidence and not a proof. By Theorem~5 and Proposition~6, the three equivalent statements in Remark~4.5 of [3, version 3] all fail for $d >= 42$: that the maximal purity is $P_"two" (d)$, that a two-level spectrum attains it, and that every APPT spectrum with $c >= 3$ distinct eigenvalues can be replaced by one with fewer distinct eigenvalues and no smaller purity.

#context [*Computer checks.* The main identities of this note, the signs of the two numerators in the proof of Theorem~5 and the exact excess values behind @values were checked by computer algebra (Symbolica, #counter("checks").final().first() checks) while this document was compiled. The sums over $i$ and $j$, the inequalities and the reasoning between the formulas are not covered by these checks.]

#heading(numbering: none)[References]
#set text(size: 9.2pt)
#set enum(numbering: "[1]")
+ J. Ahiable, N. B. T. Kothakonda and A. Winter, The geometry of absolute separability and other convex matrix properties from spectrum, #link("https://arxiv.org/abs/2608.03390v2")[arXiv:2608.03390v2] (2026).
+ R. Hildebrand, Positive partial transpose from spectra, Phys. Rev. A *76*, 052325 (2007), #link("https://doi.org/10.1103/PhysRevA.76.052325")[doi:10.1103/PhysRevA.76.052325].
+ KNBT, JA and AW, Extreme points of the absolutely PPT set with two distinct eigenvalues, unpublished companion manuscript, versions 2 and 3 (2026).

// ---------- changes from the original note of November 26, 2026 (for the authors) -------------------
// - Theorem 3 combines Theorem 3.1 and Proposition 4.2. Part (c) has a new proof. It needs only the
//   negative discriminant of the quadratic form h, and not the discriminant of the cubic g_d or the real roots of that discriminant.
// - Proposition 4 and Theorem 5 are new. The open range was 6 <= d <= 52 and is now 6 <= d <= 41.
// - Proposition 6 replaces the citation of Theorem 4.4 of the companion manuscript. That theorem is in version 3, but not in version 4.
// - Remark 4.3 had a slip: raising the D - 1 entries by beta adds -beta (J - I - e_1 e_2^T - e_2 e_1^T) to L, not -beta (J - I).
// - Remark 4.4: the numerical search missed counterexamples at two of the tested dimensions. Proposition 4 and F > 0 hold for
//   d = 44 with alpha = 0.06, beta = 0.03 and 495 eigenvalues 1 + beta, and for
//   d = 48 with alpha = 0.07, beta = 0.03 and 594 eigenvalues 1 + beta.
// - Remark 4.4: the certificates for d = 3, 4, 5 have been verified again, with their own scripts and with independent code.
// - The checks in this file replace the algebraic checks of the notebook verify_purity_counterexample_d53.ipynb. Two parts of the
//   notebook are not repeated here: its checks of Lemma 2.1 (exact for d = 3, numerical for d = 53) and its numerical search for
//   negative eigenvalues of partial transposes at d = 53.
// - A remark on [1], version 2: in Case 1 of the proof of Corollary 6.4 (pages 27 and 28), m/(m^2 - 1)^2 should be m/((m^2 - 1) n),
//   and the two inequalities before Case 2 should be reversed. The statement of the corollary is not affected.
