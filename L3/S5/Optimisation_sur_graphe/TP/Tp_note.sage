from sage.all import *

def is_valid_affectation(l:list[bool,bool]) -> bool: 
    for i in range(len(l)):
        if not(l[i][0] or l[i][1]):
            return False
    return True

def fnc2sat_to_digraph(F:list[int,int])-> DiGraph:# on note une formule F tq xi est note i et \bar{x_i} est note -i avec des i succin ex:[[-1,2],[2,-2]]
    g=DiGraph()
    for i in range(len(F)):
        for j in range(2):
            g.add_vertex(int_to_string(F[i][j]))

        for j in range(2):
            g.add_edge((int_to_string(-F[i][1-j]),int_to_string(F[i][j])))

    return g


def sign(x:int) -> str:
    if x>=0 :
        return ""
    else : 
        return "-"

def int_to_string(i:int)-> str:
    return f"{sign(i)}x{abs(i)}"


def test_ex4():
    F=[
        [1,-2],
        [3,4],
        [-2,-3],
        [4,-5],
        [2,-5]
        ]

    
    d=fnc2sat_to_digraph(F).plot()
    d.save("tp_note_test.png")

def tarjan(G: DiGraph)->list[list[str]]:
    num = {}
    count=0
    low = {}
    P = []
    in_P= {}
    CC=[]

    def parcour(v):
        nonlocal count
        num[v]=count
        low[v]=count
        count+=1
        P.append(v)
        in_P[v]=True

        for w in G.neighbors_out(v):
            if not w in num:
                parcour(w)
                low[v]=min(low[v],low[w])
            elif in_P[w]:
                low[v]=min(low[v],num[w])

        if low[v] == num[v]:
            cc=[]
            while True:
                s=P.pop()
                in_P[s]=false
                cc.append(s)
                if s==v:
                    break
            CC.append(cc)

    for v in G.vertices():
        if not v in num:
            parcour(v)
    return CC



def lit_to_var(x:str)->str:
    if x[0]=="-": return x[1:]
    return x

def is_satisfiable2(CFC: list[list[str]]) -> bool:
    for cfc in CFC:
        vus = set()
        for s in cfc:
            v = lit_to_var(s)
            if v in vus:       # x et -x dans la même CFC
                return False
            vus.add(v)
    return True

def solve(F:list[list[int]]):
    G = fnc2sat_to_digraph(F)
    CFC = tarjan(G) 

    if not is_satisfiable2(CFC):
        return None

    comp = {}
    for k, cc in enumerate(CFC):
        for s in cc:
            comp[s] = k

    aff = {}
    for s in comp:
        v = lit_to_var(s)
        if v in aff:
            continue
        pos, neg = v, "-" + v
        if pos in comp and neg in comp:
            aff[v] = comp[pos] < comp[neg]
        else:
            aff[v] = pos in comp
    return aff


def is_satisfiable(CFC: list[list[str]]) -> dict:
    for cfc in CFC:
        vus = set()
        for s in cfc:
            v = lit_to_var(s)
            if v in vus:       # x et -x dans la même CFC
                return None
            vus.add(v)
    
    aff={}
    for cfc in CFC :
        for s in cfc:
            v=lit_to_var(s)
            if not v in aff:
                aff[v]= v==s ## v==s signifie que le literal est la variable, donc si pas de - alors vrai
    return aff
    

def solve_fnc2sat(F:list[list[int]]):
    G = fnc2sat_to_digraph(F)
    CFC = tarjan(G) 
    return is_satisfiable(CFC)

        
    

    
    


def test_tarjan():
    g=DiGraph()
    g.add_vertices(["A","B","C","D","E","F","G"])
    g.add_edges([
        ("A","B"),
        ("B","G"),
        ("G","A"),
        ("G","F"),
        ("F","E"),
        ("E","F"),
        ("E","C"),
        ("B","F"),
        ("B","C"),
        ("C","D"),
        ("D","C")
    ]
    )
    g.plot().save("test_tarjan.png")
    print(tarjan(g))

def test_solver():
    F=[
    [1,-2],
    [3,4],
    [-2,-3],
    [4,-5],
    [2,-5]
    ]
    print(solve_fnc2sat(F))

test_solver()
test_tarjan()