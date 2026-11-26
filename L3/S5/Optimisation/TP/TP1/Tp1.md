# Ex 1 :

## Q1:

Les etats sont representer par un couple $(x,y)$ dans lequel , $x$ represente l cruche de 3L et $y$ la cruche de 5L.

ex:

- (3,5)

- (0,2)

## Q2:

$S_0=$ les 2 jare sont vides.

$A=$ remplir /vidé une jarre du plus possible

$cout(s,s')=1$ minimiser le nombre d'étape

$succ(s,a)=$

- vide une jarre sur le sol :

  - $(x,y) \to (x,0)$

  - $(x,y) \to (0,y)$

- remplir la jarre:

  - $(x,y) \to (x,5)$

  - $(x,y) \to (3,y)$

- transferer le cotenue d'une jarre a l'autre:

  - $(x,y) \to (x-k,y+k)$ avec k la quantite max qui peut rentre dans y

  - $(x,y) \to (x+k,y-k)$ avec k la quantite max qui peut rentre dans x

$T=(x,4)$

## Q3:

$x\in [0,3],y\in[0,5]$ donc $|S|=4*6=24$ etat

## Q4:

refaire le graphe au propre

## Q5 :

**2 solution** possibles :

- $S_0\to (3,0) \to (0,3) \to (3,3) \to (1,5) \to (1,0) \to (0,1) \to (3,1) \to (0,4)$

- $S_0 \to (0,5) \to(3,2) \to(0,2) \to(2,0) \to(2,5) \to(3,4)$

# Ex2 :

## Q1:

nb etat = $2^{n(n-1)}*n^2\approx O(2^n)$

# TP2

## Q1

on fais un BFS car pour chque noeud on ajoute ses noeud a la fin de la liste de traitement.

## Q2

$O(8^{n^2-1})$


