# PROJET GRAPHE 2026

**Trinôme:** 
Ronan CHAPPA
Elijah COLOMBIER
Sylvestre FLAHAUX

# Plan :

- [Q1](#q1-).............................................................................................................................................
- [Q2](#q2-).............................................................................................................................................
- [Q3](#q3-).............................................................................................................................................
- [Q4](#q4-).............................................................................................................................................
- [Q5](#q5-).............................................................................................................................................

# Q1 :

Avec n variable on a $2n$ litereaux car $\forall x_i , i\in [1,n]; x_i ,\bar{x_i} \in C$

Chaque literaux est dans au plus $n$ clause et comme $(x_1 \lor x_2) \equiv (x_2 \lor x_1)$ donc on reduit de moitier le nombre de clause totale.

De plus on considère que $(x_1 \lor x_1)$ est une clause valide

On a donc $|C|=\frac{(2n)^2}{2}=2n^2$.

# Q2 :

$(x_1 \lor x_2) \land (x_1 \lor \bar{x_2}) \land (\bar{x_1} \lor x_2) \land (\bar{x_1} \lor \bar{x_2})$ n'est pas satisfiable.

# Q3 :

La fonction `is_valid_affectation` permet de vérifier si une affectation satisfait toutes les clauses. Elle prend comme argument une liste de clauses, et les comparent une à une avec un opérateur OR. La fonction retourne faux si une clause n'est pas vérifié

Code :

```python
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
```

Complexité : O(m) avec m le nombre de clauses

# Q4 :

La fonction `fnc2sat_to_digraph` crée un graphe orienté à partir d'une liste de clauses.
Code :

```python
def fnc2sat_to_digraph(F: list[list[str]]) -> DiGraph:
    """Construit le graphe d'implication à partir des clauses 2-SAT."""
    g = DiGraph()
    for i in range(len(F)):
        for j in range(2):
            g.add_vertex(F[i][j])

        for j in range(2):
            g.add_edge(opposed_literal(F[i][1 - j]), F[i][j])

    return g
```

# Q5 :

Pour déterminer si une formule 2-FNC est satisfiable, il suffit de vérifier que dans chaque composante fortement connexe aucune variable et sa négation n'apparaissent dans la même CFC $(\forall cc_i \in CC,\ \forall j \in [1, n],\ \neg(x_j \in cc_i \land \neg x_j \in cc_i))$. Pour cela, on applique l'algorithme de Tarjan afin d'obtenir toutes les composantes fortement connexes, puis on vérifie cette propriété dans chacune d'elles.

### Idées clés sur Tarjan (pour 2-SAT)

- **Parcours en profondeur (DFS) + pile :** Tarjan suit l'exploration en profondeur avec une pile active (`P`) et deux valeurs par sommet : son numéro de visite (`num`) et le plus petit numéro atteignable depuis son sous-arbre (`low`).
- **Détection d'une CFC :** quand `low[v] == num[v]`, `v` est la racine d'une composante fortement connexe ; on dépile jusqu'à `v` pour former la CFC.
* **Ordre topologique inverse :** les CFC sont ajoutées à `CC` au moment où la récursion remonte, ce qui les ordonne **des puits vers les sources** dans le graphe condensé.
- **Lien avec 2-SAT :** cet ordre permet d'affecter `True` aux premiers littéraux rencontrés (en aval) sans qu'une implication ne force de contradiction plus loin.

**Algorithme de Tarjan :**

```python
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
```

Tarjan renvoie la liste des CFC des puits vers les sources. On attribue à chaque littéral non encore affecté la valeur True (soit $x_i = \text{True}$ si le littéral est $x_i$, soit $x_i = \text{False}$ si le littéral est $-x_i$), en ignorant les variables déjà évaluées.

Remarque : comme on traite d'abord les composantes en aval (puits), les implications sortantes ne créent pas de contradiction vers des composantes déjà rendues vraies.

```python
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
```

Enfin, `solve_fnc2sat()` enchaîne les étapes : elle construit le graphe d'implication, calcule les CFC avec `tarjan`, vérifie la satisfiabilité et renvoie l'affectation triée si la formule est satisfiable, ou `None` sinon.

```python
def solve_fnc2sat(F: list[list[str]]) -> dict[str, bool] | None:
    """Résout une formule 2-SAT et renvoie l'affectation triée ou None."""
    G = fnc2sat_to_digraph(F)
    CFC = tarjan(G)
    aff = is_satisfiable(CFC)
    if aff is None:
        return None
    return dict(sorted(aff.items()))
```