import math
from numpy import random as rd
import numpy as np
import matplotlib.pyplot as plt

def moindre_carre(xi,yi):
    somme_xi=sum(xi)
    somme_yi=sum(yi)
    assert(len(xi)==len(yi))
    n=len(xi)
    approx_a= (n * sum(map(lambda x,y: x*y,xi,yi)) - (somme_xi*somme_yi)) / (n * sum(map(lambda x:x**2,xi)) - somme_xi**2)
    approx_b= (somme_yi/n) - (approx_a*somme_xi/n)

    return approx_a,approx_b

def J(xi,yi,a,b):
    assert(len(xi)==len(yi))
    n= len(xi)
    return sum(map(lambda x,y:(a*x+b-y)**2,xi,yi)) / (2*n)

def optimisation(xi,yi,gamma):
    a0=0
    b0=0

    assert(len(xi)==len(yi))
    n= len(xi)

    ak=a0
    bk=b0

    ak1=ak-(gamma*sum(map(lambda x,y :x*(ak*x+bk-y),xi,yi))/n)
    bk1=bk-(gamma*sum(map(lambda x,y :(ak*x+bk-y),xi,yi))/n)

    while abs(J(xi,yi,ak1,bk1)-J(xi,yi,ak,bk))>= 0.001 :
        ak=ak1
        bk=bk1

        ak1=ak-(gamma*sum(map(lambda x,y :x*(ak*x+bk-y),xi,yi))/n)
        bk1=bk-(gamma*sum(map(lambda x,y :(ak*x+bk-y),xi,yi))/n)

    return ak1,bk1

def rmse(yi,approx_yi):
    return math.sqrt(sum(map(lambda y,approx_y : (approx_y-y)**2,yi,approx_yi))/len(yi))

def coef_determination(yi,approx_yi):
    means=sum(yi)/len(yi)
    return sum(map(lambda approx_y : (approx_y-means)**2,approx_yi))   /   sum(map(lambda y : (y-means)**2,yi))

def generation_nuage_de_point_aleatoire(n,a,b):
    xi=[]
    yi=[]
    for i in range(n):
        x= rd.uniform(0,1)
        xi.append(x)
        yi.append(a*x +b + rd.uniform(0,1)/10)
    return xi,yi

def data():
    T=[14.2,16.4,11.9,15.2,18.5,22.1,19.4,25.1,23.4,18.1,22.6,17.2]
    nb_vente=[215,325,185,322,406,522,412,614,544,421,445,408]
    return T,nb_vente

def test_point():
    xi,yi=generation_nuage_de_point_aleatoire(100,1,0.3)

    abscisse=np.linspace(0,1,1000)
    a1,b1=moindre_carre(xi,yi)
    print(a1,b1)
    f=list(map(lambda x: a1*x +b1,abscisse))

    a2,b2=optimisation(xi,yi,0.1)
    print(a2,b2)
    g=list(map(lambda x: a2*x +b2,abscisse))


    plt.scatter(xi,yi)
    plt.plot(abscisse,f)
    plt.plot(abscisse,g)
    plt.savefig("nuage.png", dpi=150, bbox_inches="tight")
    plt.close()

def test_glace():
    xi,yi=data()

    abscisse=np.linspace(5,30,1000)
    a1,b1=moindre_carre(xi,yi)
    f=list(map(lambda x: a1*x +b1,abscisse))

    a2,b2=optimisation(xi,yi,0.00001)
    g=list(map(lambda x: a2*x +b2,abscisse))


    plt.scatter(xi,yi)
    plt.plot(abscisse,f)
    plt.plot(abscisse,g)
    plt.savefig("glace.png", dpi=150, bbox_inches="tight")
    plt.close()

    for x in (13, 20, 27):
        print(int(a1 * x + b1))

#test_point()
test_glace()
