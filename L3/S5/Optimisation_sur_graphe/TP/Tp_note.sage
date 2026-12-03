from sage.all import DiGraph


def is_valid_affectation(clauses: list[list[str]], aff: dict[str, bool]) -> bool:
    """Vérifie si l'affectation satisfait toutes les clauses."""
    enhanced_dict = {}
    for v in aff:
        enhanced_dict[v] = aff[v]
        enhanced_dict[opposed_literal(v)] = not aff[v]

    for i in range(len(clauses)):
        if not (enhanced_dict[clauses[i][0]] or enhanced_dict[clauses[i][1]]):
            return False
    return True


def fnc2sat_to_digraph(F: list[list[str]]) -> DiGraph:
    """Construit le graphe d'implication à partir des clauses 2-SAT."""
    g = DiGraph()
    for i in range(len(F)):
        for j in range(2):
            g.add_vertex(F[i][j])

        for j in range(2):
            g.add_edge(opposed_literal(F[i][1 - j]), F[i][j])

    return g


def opposed_literal(lit: str) -> str:
    """Renvoie le littéral opposé ('x1' <-> '-x1')."""
    if lit[0] == "-":
        return lit[1:]
    else:
        return "-" + lit


def tarjan(G: DiGraph) -> list[list[str]]:
    """Renvoie les CFC de G (des puits vers les sources)."""
    num = {}
    count = 0
    low = {}
    P = []
    in_P = {}
    CC = []

    def parcour(v: str) -> None:
        nonlocal count
        num[v] = count
        low[v] = count
        count += 1
        P.append(v)
        in_P[v] = True

        for w in G.neighbors_out(v):
            if w not in num:
                parcour(w)
                low[v] = min(low[v], low[w])
            elif in_P[w]:
                low[v] = min(low[v], num[w])

        if low[v] == num[v]:
            cc = []
            while True:
                s = P.pop()
                in_P[s] = False
                cc.append(s)
                if s == v:
                    break
            CC.append(cc)

    for v in G.vertices():
        if v not in num:
            parcour(v)
    return CC


def lit_to_var(x: str) -> str:
    """Retire le '-' éventuel d'un littéral."""
    if x[0] == "-":
        return x[1:]
    return x


def is_satisfiable(CFC: list[list[str]]) -> dict[str, bool] | None:
    """Renvoie une affectation valide depuis les CFC de Tarjan, ou None si contradiction."""
    for cfc in CFC:
        vus = set()
        for s in cfc:
            v = lit_to_var(s)
            if v in vus:
                return None
            vus.add(v)

    aff = {}
    for cfc in CFC:
        for s in cfc:
            v = lit_to_var(s)
            if v not in aff:
                aff[v] = (v == s)
    return aff


def solve_fnc2sat(F: list[list[str]]) -> dict[str, bool] | None:
    """Résout une formule 2-SAT et renvoie l'affectation triée ou None."""
    G = fnc2sat_to_digraph(F)
    CFC = tarjan(G)
    aff = is_satisfiable(CFC)
    if aff is None:
        return None
    return dict(sorted(aff.items()))
  
def test_literals() -> None:
    """Teste la négation et l'extraction du nom de variable."""
    assert opposed_literal("x1") == "-x1"
    assert opposed_literal("-x1") == "x1"
    assert lit_to_var("x2") == "x2"
    assert lit_to_var("-x2") == "x2"

def test_digraph_conversion() -> None:
    """Teste la construction du graphe d'implication à partir des clauses."""
    clauses = [["x1", "-x2"]]
    g = fnc2sat_to_digraph(clauses)

    assert g.has_edge("-x1", "-x2")
    assert g.has_edge("x2", "x1")
    assert not g.has_edge("x1", "-x2")

def test_tarjan() -> None:
    """Teste le calcul des CFC sur deux cycles reliés : (A <-> B) -> (C <-> D)."""
    g = DiGraph()
    g.add_vertices(["A", "B", "C", "D"])
    g.add_edges([("A", "B"), ("B", "A"), ("B", "C"), ("C", "D"), ("D", "C")])

    sccs = tarjan(g)
    sccs_norm = sorted([sorted(c) for c in sccs])
    assert sccs_norm == [["A", "B"], ["C", "D"]]

def test_satisfiability_and_assignment() -> None:
    """Teste la détection de satisfiabilité et la génération d'affectation."""
    # Cas satisfiable avec cycles
    cfc_sat = [["x2"], ["-x1"], ["x1"], ["-x2"]]
    aff = is_satisfiable(cfc_sat)
    assert aff != None
    assert is_valid_affectation([["x1", "x2"], ["-x1", "x2"], ["-x1", "-x2"]], aff) == True

    # Cas insatisfiable : x1 et -x1 dans la même CFC
    cfc_unsat = [["x1", "-x1"]]
    assert is_satisfiable(cfc_unsat) == None

def test_valid_affectation_check() -> None:
    """Teste la validation d'une affectation vraie ou fausse."""
    clauses = [["x1", "x2"], ["-x1", "x3"]]
    assert is_valid_affectation(clauses, {"x1": False, "x2": True, "x3": True}) == True
    assert is_valid_affectation(clauses, {"x1": False, "x2": False, "x3": True}) == False

def test_solve_fnc2sat() -> None:
    """Teste la résolution complète bout en bout."""
    f_sat = [["x1", "-x2"], ["x3", "x4"], ["-x2", "-x3"], ["x4", "-x5"], ["x2", "-x5"]]
    aff_sat = solve_fnc2sat(f_sat)
    assert aff_sat != None
    assert is_valid_affectation(f_sat, aff_sat) == True

    f_unsat = [["x1", "x1"], ["-x1", "-x1"]]
    assert solve_fnc2sat(f_unsat) == None

def run_all_tests() -> None:
    """Exécute toutes les fonctions de test."""
    test_literals()
    test_digraph_conversion()
    test_tarjan()
    test_satisfiability_and_assignment()
    test_valid_affectation_check()
    test_solve_fnc2sat()
    print("Tous est bon!")


run_all_tests()