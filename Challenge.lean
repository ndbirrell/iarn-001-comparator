import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.Real.Sqrt

/-!
IARN-001. Standalone specification for Lean 4.37.0.
Read this file without the solution. No project definitions are imported.
Each 'sorry' marks a question, not an accepted proof. See comparator.json.
One vacuum with Bob index b, excited indices (s,b). The exact optima use
unit excitation costs. See 'approximation' for arbitrary weights above the gap.
-/
set_option autoImplicit false
noncomputable section
namespace EnergyBit
open Matrix
open scoped ComplexOrder

abbrev Basis (B S : Type) := B ⊕ (S × B)
abbrev Joint (B S : Type) := Matrix (Basis B S) (Basis B S) ℂ
variable {B S J Y : Type}

-- Normal states on arbitrary coordinate sets. The partial trace includes the vacuum.
def marginal (X : Joint B S) : Matrix B B ℂ :=
  Matrix.of fun i j => X (.inl i) (.inl j) + ∑' s, X (.inr (s,i)) (.inr (s,j))

def inputs (e : ℝ) (X Z : Joint B S) : Prop :=
  X.PosSemidef ∧ HasSum (fun i => (X i i).re) 1 ∧
  Z.PosSemidef ∧ HasSum (fun i => (Z i i).re) 1 ∧
  marginal X = marginal Z ∧
  (∑' p : S × B, (X (.inr p) (.inr p)).re) ≤ e ∧
  (∑' p : S × B, (Z (.inr p) (.inr p)).re) ≤ e

def twoLevels (D : Matrix B B ℂ) : Prop :=
  ∀ b : Finset B, (D.submatrix (fun i : b => i.val) (fun i : b => i.val)).rank ≤ 2

def prob (X T : Joint B S) := (∑' i, ∑' j, X i j * T j i).re

def reduced [Fintype S] (X : Joint B S) : Matrix B B ℂ :=
  Matrix.of fun i j => X (.inl i) (.inl j) + ∑ s, X (.inr (s,i)) (.inr (s,j))

def finiteInputs [Fintype B] [Fintype S] (w : S → ℝ) (e : ℝ) (X Z : Joint B S) : Prop :=
  X.PosSemidef ∧ Z.PosSemidef ∧ X.trace = 1 ∧ Z.trace = 1 ∧ reduced X = reduced Z ∧
  (∑ p : S × B, w p.1 * (X (.inr p) (.inr p)).re) ≤ e ∧
  (∑ p : S × B, w p.1 * (Z (.inr p) (.inr p)).re) ≤ e

-- A qubit signal and n receiver levels. Effect T declares input zero.
abbrev Small (n : ℕ) := Joint (Fin n) Unit
def witness (n : ℕ) (e v : ℝ) : Prop :=
  ∃ X Z T : Small n, finiteInputs (fun _ => 1) e X Z ∧ T.PosSemidef ∧
    (1-T).PosSemidef ∧ ((X*T).trace.re + (Z*(1-T)).trace.re)/2 = v

-- A sharp score means both an attained value and an upper bound.
def unrestricted (e v : ℝ) : Prop :=
  witness 3 e v ∧
  ∀ {B S : Type} [DecidableEq B] [DecidableEq S] (X Z T : Joint B S),
    inputs e X Z → T.PosSemidef → (1-T).PosSemidef → (prob X T + prob Z (1-T))/2 ≤ v

def restricted (e v : ℝ) : Prop :=
  witness 2 e v ∧
  ∀ {B S : Type} [DecidableEq B] [DecidableEq S] (X Z T : Joint B S),
    inputs e X Z → T.PosSemidef → (1-T).PosSemidef → twoLevels (marginal X) →
    (prob X T + prob Z (1-T))/2 ≤ v

def d3 (e r : ℝ) :=
  r + Real.sqrt ((1-r)^2 - (1-e-r-Real.sqrt (e^2-r^2))^2)

def d2 (e r : ℝ) :=
  r/2 + Real.sqrt ((1-r/2)^2 - (Real.sqrt ((1-e)*(1-e-r))-Real.sqrt (e^2-r^2))^2)

def best (f : ℝ → ℝ → ℝ) (e r : ℝ) : Prop :=
  0 ≤ r ∧ r ≤ e ∧ ∀ t, 0 ≤ t → t ≤ e → f e t ≤ f e r

variable {e r W U : ℝ}

-- Theorem 1. These questions expressly include existence of the optimisers.
theorem three (he : 0 ≤ e) : ∃ v, unrestricted e v := by
  sorry

theorem two (he : 0 ≤ e) : ∃ u, restricted e u := by
  sorry

theorem formula3 (he : 0 ≤ e) (hl : e ≤ Real.sqrt 2 - 1) (hr : best d3 e r) :
    unrestricted e ((1 + d3 e r)/2) := by
  sorry

theorem formula2 (he : 0 ≤ e) (hl : e ≤ 2*Real.sqrt 3 - 3) (hr : best d2 e r) :
    restricted e ((1 + d2 e r)/2) := by
  sorry

theorem optimizer3 (he : 0 ≤ e) (hl : e < Real.sqrt 2 - 1) :
    (∃! t, best d3 e t) ∧ (0 < e → ∀ t, best d3 e t → 0 < t ∧ t < e) := by
  sorry

theorem optimizer2 (he : 0 ≤ e) (hl : e < 2*Real.sqrt 3 - 3) :
    (∃! t, best d2 e t) ∧ (0 < e → ∀ t, best d2 e t → 0 < t ∧ t < e) := by
  sorry

theorem thresholds (he : 0 ≤ e) :
    (unrestricted e 1 ↔ Real.sqrt 2 - 1 ≤ e) ∧
    (restricted e 1 ↔ 2*Real.sqrt 3 - 3 ≤ e) := by
  sorry

theorem strict (he : 0 < e) (hl : e < 2*Real.sqrt 3 - 3) :
    ∃ u v, restricted e u ∧ unrestricted e v ∧ u < v := by
  sorry

theorem quarter :
    unrestricted (1/4) (19/20) ∧ ∃ u, restricted (1/4) u ∧
    0.938085322226523572437192 < u ∧ u < 0.9380853222265235724371925 := by
  sorry

-- Theorem 2. Y is any set of settings. The preparation pair precedes every choice.
section
variable [Fintype J] {P Q : Y → J → ℝ}

def attainable (e : ℝ) (P Q : Y → J → ℝ) : Prop :=
  ∃ (B S : Type) (_ : DecidableEq B) (_ : DecidableEq S)
    (X Z : Joint B S) (T : Y → J → Joint B S),
    inputs e X Z ∧ (∀ y j, (T y j).PosSemidef) ∧ (∀ y, ∑ j, T y j = 1) ∧
    (∀ y j, P y j = prob X (T y j)) ∧ (∀ y j, Q y j = prob Z (T y j))

def retained (e r : ℝ) (P Q : J → ℝ) : Prop :=
  (∀ j, 0 ≤ P j) ∧ (∀ j, 0 ≤ Q j) ∧ (∑ j, P j) = 1 ∧ (∑ j, Q j) = 1 ∧
  ∃ p q : J → ℝ, (∀ j, 0 ≤ p j ∧ p j ≤ P j) ∧ (∀ j, 0 ≤ q j ∧ q j ≤ Q j) ∧
    (∑ j, p j) = 1-r ∧ (∑ j, q j) = 1-r ∧
    1-e-r-Real.sqrt (e^2-r^2) ≤ ∑ j, Real.sqrt (p j*q j)

theorem common_pair (h : attainable e P Q) :
    ∃ (X Z : Small 3) (T : Y → J → Small 3),
      finiteInputs (fun _ => 1) e X Z ∧
      (∀ y j, (T y j).PosSemidef) ∧ (∀ y, ∑ j, T y j = 1) ∧
      (∀ y j, P y j = (X * T y j).trace.re) ∧
      (∀ y j, Q y j = (Z * T y j).trace.re) := by
  sorry

theorem criterion (he : 0 ≤ e) (hl : e ≤ Real.sqrt 2 - 1) :
    attainable e P Q ↔ ∃ r, 0 ≤ r ∧ r ≤ e ∧ ∀ y, retained e r (P y) (Q y) := by
  sorry

theorem all_laws (hl : Real.sqrt 2 - 1 ≤ e) :
    attainable e P Q ↔ ∀ y, (∀ j, 0 ≤ P y j) ∧ (∀ j, 0 ≤ Q y j) ∧
      (∑ j, P y j) = 1 ∧ (∑ j, Q y j) = 1 := by
  sorry
end


-- One deterministic input. The other law is parametrised by q = P(0|1).
theorem deterministic (he : 0 ≤ e) (hl : e ≤ Real.sqrt 2 - 1)
    {q : ℝ} (hq : 0 ≤ q) (hq' : q ≤ 1) :
    attainable e (fun _ : Unit => ![1,0]) (fun _ : Unit => ![q,1-q]) ↔
      ∃ r, 0 ≤ r ∧ r ≤ e ∧ (1-e-r-Real.sqrt (e^2-r^2))^2 ≤ (1-r)*q := by
  sorry

-- Corollary 8. false = forced guess, true = answer only without error.
-- g is the probability of guessing zero and w is the probability of answering.
def scores (e W U : ℝ) : Prop :=
  ∃ (K : Type) (_ : Fintype K) (P Q : Bool → K → ℝ) (g w : K → ℝ),
    attainable e P Q ∧ (∀ j, 0 ≤ g j ∧ g j ≤ 1) ∧
    (∀ j, 0 ≤ w j ∧ w j ≤ 1 ∧ (w j = 0 ∨ P true j = 0 ∨ Q true j = 0)) ∧
    (∑ j, (g j * P false j + (1-g j) * Q false j))/2 = W ∧
    (∑ j, w j * (P true j + Q true j))/2 = U

theorem tradeoff (he : 0 ≤ e) (hl : e ≤ Real.sqrt 2 - 1)
    (hw : 1/2 ≤ W) (hw' : W ≤ 1) (h0 : 0 ≤ U) (h1 : U ≤ 1) :
    scores e W U ↔ ∃ r, 0 ≤ r ∧ r ≤ e ∧
      W ≤ (1+d3 e r)/2 ∧ U ≤ e+r+Real.sqrt (e^2-r^2) := by
  sorry

theorem rectangle (hl : Real.sqrt 2 - 1 ≤ e)
    (hw : 1/2 ≤ W) (hw' : W ≤ 1) (h0 : 0 ≤ U) (h1 : U ≤ 1) :
    scores e W U := by
  sorry

theorem quarter_tradeoff :
    scores (1/4) (19/20) (3/5) ∧
    ∀ w u, scores (1/4) w u → 19/20 ≤ w → u ≤ 3/5 := by
  sorry

-- Lemma 7. Direct operator formulation, original weights, uniform over ALL contractions.
section
variable {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

def entry (u : Basis B S → H) (A : H →L[ℂ] H) : Joint B S :=
  Matrix.of fun i j => inner ℂ (u i) (A (u j))

def normal (u : Basis B S → H) (A : H →L[ℂ] H) : Prop :=
  (∀ x y, inner ℂ (A x) y = inner ℂ x (A y)) ∧
  (∀ x, 0 ≤ inner ℂ x (A x)) ∧
  HasSum (fun i => (inner ℂ (u i) (A (u i))).re) 1

def capped (w : S → ℝ) (e : ℝ) (X : Joint B S) : Prop :=
  ∃ t, HasSum (fun p : S × B => w p.1 * (X (.inr p) (.inr p)).re) t ∧ t ≤ e

def embed (b : Finset B) (s : Finset S) : Basis b s ↪ Basis B S :=
  let i : b ↪ B := Function.Embedding.subtype _
  let j : s ↪ S := Function.Embedding.subtype _
  i.sumMap (j.prodMap i)

-- Test finite states using the compression of the original observable, with no postselection.
def closeTests (u : Basis B S → H) (A : H →L[ℂ] H)
    (b : Finset B) (s : Finset S) (X : Joint b s) (ε : ℝ) : Prop :=
  ∀ T : H →L[ℂ] H, ‖T‖ ≤ 1 →
    ∃ z : ℂ, HasSum (fun i => inner ℂ (u i) (A (T (u i)))) z ∧
      ‖z - (X * (entry u T).submatrix (embed b s) (embed b s)).trace‖ < ε

theorem approximation (u : Basis B S → H) (ho : Orthonormal ℂ u)
    (hp : ∀ x y : H, HasSum (fun i => inner ℂ x (u i) * inner ℂ (u i) y) (inner ℂ x y))
    (A C : H →L[ℂ] H) (ha : normal u A) (hc : normal u C)
    (hs : marginal (entry u A) = marginal (entry u C))
    (w : S → ℝ) (hg : ∀ s, 1 ≤ w s)
    (ca : capped w e (entry u A)) (cc : capped w e (entry u C)) (ε : ℝ) (he : 0 < ε) :
    ∀ᶠ a : Finset B × Finset S in Filter.atTop,
      ∃ X Z : Joint a.1 a.2, finiteInputs (fun j => w j.val) e X Z ∧
        (twoLevels (marginal (entry u A)) → (reduced X).rank ≤ 2) ∧
        closeTests u A a.1 a.2 X ε ∧ closeTests u C a.1 a.2 Z ε := by
  sorry
end

end EnergyBit
end
