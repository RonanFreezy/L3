import matplotlib.pyplot as plt
import numpy as np

def poisson(k,lam):
    return (lam**k * np.exp(-lam)) / fact(k)

def fact(x):
    if x==0: return 1
    return fact(x-1)*x



def ex1():

    lams=[1,5,20,35] # teste les different lamba

    for j in range(len(lams)): 

        sim_point=np.random.poisson(lams[j],10000)
        point = [i for i in range(int(max(sim_point)+1))] 
        calculate_point=list(map(lambda x :poisson(x,lams[j]),point))

        plt.plot(point,calculate_point)
        plt.hist(sim_point,'auto',density=True)

        plt.show()


def binnew(n,k):
    return fact(n)/(fact(k) * fact(n-k))

def binomial(n,k,p):
    return binnew(n,k)* p**k * (1-p)**(n-k)


def ex2():

    P=[0.01,0.5,0.85] # teste les different p
    n=50

    point = np.linspace(0,n,1000) 


    for p in P: 

        sim_point=np.random.binomial(n,p,100000)
        calculate_point=list(map(lambda x:binomial(n,x,p),point))

        plt.plot(point,calculate_point)
        plt.hist(sim_point,'auto',density=True)

        plt.show()

def normal(u, s, k):
    return 1 / (s * np.sqrt(2 * np.pi)) * np.exp(-((k - u) ** 2) / (2 * s ** 2))

def ex3():

    u=20
    s=np.sqrt(50*0.25)

    sim_point=np.random.normal(u,s,100000)
    point = np.linspace(0,max(sim_point),1000) 
    calculate_point=list(map(lambda x:normal(u,s,x),point))
    
    plt.plot(point,calculate_point)
    plt.hist(sim_point,'auto',density=True)
    plt.show()

def exponential(lam,k):
    return lam * np.exp(-lam * k)

def ex4():

    lams=[0.5,0.7,2] # teste les different lamba

    for j in range(len(lams)): 

        sim_point=np.random.exponential(1/lams[j],10000)
        point = np.linspace(0,max(sim_point),1000) 
        calculate_point=list(map(lambda x :exponential(lams[j],x),point))

        plt.plot(point,calculate_point)
        plt.hist(sim_point,'auto',density=True)

        plt.show()


ex4()