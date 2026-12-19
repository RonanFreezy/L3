import matplotlib.pyplot as plt
import numpy as np


def poisson(k, lam):
    """PMF (loi de probabilite discrete) de la loi de Poisson de parametre lam."""
    return (lam**k * np.exp(-lam)) / fact(k)


def fact(x):
    """Factorielle recursive de x (suppose x >= 0 entier)."""
    if x == 0:
        return 1
    return fact(x - 1) * x


def ex1():
    """Compare histogramme empirique et PMF theorique pour plusieurs lois de Poisson."""
    lams = [1, 5, 20, 35]  # teste les differents lambda

    for j in range(len(lams)):
        sim_point = np.random.poisson(lams[j], 10000)
        point = [i for i in range(int(max(sim_point) + 1))]
        calculate_point = list(map(lambda x: poisson(x, lams[j]), point))

        plt.plot(point, calculate_point)
        plt.hist(sim_point, "auto", density=True)

        plt.show()


def binnew(n, k):
    """Coefficient binomial C(n, k) calcule via la factorielle."""
    return fact(n) / (fact(k) * fact(n - k))


def binomial(n, k, p):
    """PMF de la loi binomiale B(n, p)."""
    return binnew(n, k) * p**k * (1 - p) ** (n - k)


def ex2():
    """Compare simulation binomiale et courbe binomiale pour plusieurs p."""
    P = [0.01, 0.5, 0.85]  # teste les differents p
    n = 50

    point = np.linspace(0, n, 1000)

    for p in P:
        sim_point = np.random.binomial(n, p, 100000)
        calculate_point = list(map(lambda x: binomial(n, x, p), point))

        plt.plot(point, calculate_point)
        plt.hist(sim_point, "auto", density=True)

        plt.show()


def normal(u, s, k):
    """Densite de la loi normale N(u, s^2) evaluee en k."""
    return 1 / (s * np.sqrt(2 * np.pi)) * np.exp(-((k - u) ** 2) / (2 * s**2))


def ex3():
    """Compare histogramme normal et densite theorique (approximation de B(50, 0.5))."""
    u = 20
    s = np.sqrt(50 * 0.25)

    sim_point = np.random.normal(u, s, 100000)
    point = np.linspace(0, max(sim_point), 1000)
    calculate_point = list(map(lambda x: normal(u, s, x), point))

    plt.plot(point, calculate_point)
    plt.hist(sim_point, "auto", density=True)
    plt.show()


def exponential(lam, k):
    """Densite de la loi exponentielle de taux lam en k >= 0."""
    return lam * np.exp(-lam * k)


def ex4():
    """Compare simulation exponentielle (scale = 1/lam) et densite theorique."""
    lams = [0.5, 0.7, 2]  # teste les differents lambda

    for j in range(len(lams)):
        sim_point = np.random.exponential(1 / lams[j], 10000)
        point = np.linspace(0, max(sim_point), 1000)
        calculate_point = list(map(lambda x: exponential(lams[j], x), point))

        plt.plot(point, calculate_point)
        plt.hist(sim_point, "auto", density=True)

        plt.show()


def moyenne_empirique(l: list) -> float:
    """Moyenne empirique d'un echantillon."""
    return sum(l) / len(l)


def variance_empirique(l):
    """Variance empirique non corrigee (division par n)."""
    m = moyenne_empirique(l)
    return sum(map(lambda x: (x - m) ** 2, l)) / len(l)


def test_empirique():
    """Trace l'histogramme et affiche les IC (95% et 99%) avec variance connue/empirique."""
    l = [
        0.98, 1.4, 0.84, 0.86, 0.54, 0.68, 1.35, 0.76, 0.79, 0.99, 0.88, 0.75, 0.45,
        1.09, 0.68, 0.60, 1.13, 1.30, 1.20, 0.91, 0.74, 1.03, 0.61, 0.98, 0.91,
    ]
    m = moyenne_empirique(l)
    plt.hist(l, "auto", density=True)
    plt.show()
    print("variance connu")
    print("95% accuracy :", intervale_de_confiance(m, np.sqrt(0.25), 25, 1.960))
    print("99% accuracy :", intervale_de_confiance(m, np.sqrt(0.25), 25, 2.797))
    print("variance empirique")
    print("95% accuracy :", intervale_de_confiance(m, np.sqrt(variance_empirique(l)), 25, 2.0639))
    print("99% accuracy :", intervale_de_confiance(m, np.sqrt(variance_empirique(l)), 25, 2.5758))


def intervale_de_confiance(m, s, n, ta):
    """Borne inferieure et superieure d'un intervalle de confiance bilatere."""
    return m - ta * (s / np.sqrt(n)), m + ta * (s / np.sqrt(n))


# ex4()
test_empirique()


def moindre_carre(xi, yi):
    """Estimateurs analytiques (a, b) de la regression lineaire par moindres carres."""
    somme_xi = sum(xi)
    somme_yi = sum(yi)
    assert len(xi) == len(yi)
    n = len(xi)
    approx_a = (n * sum(map(lambda x, y: x * y, xi, yi)) - (somme_xi * somme_yi)) / (
        n * sum(map(lambda x: x**2, xi)) - somme_xi**2
    )
    approx_b = (somme_yi / n) - (approx_a * somme_xi / n)

    return approx_a, approx_b


def J(xi, yi, a, b):
    """Fonction cout quadratique moyenne J(a, b) pour la descente de gradient."""
    assert len(xi) == len(yi)
    n = len(xi)
    return sum(map(lambda x, y: (a * x + b - y) ** 2, xi, yi)) / (2 * n)


def optimisation(xi, yi, gamma):
    """Estime (a, b) par descente de gradient jusqu'au seuil de variation 0.001."""
    a0 = 0
    b0 = 0

    assert len(xi) == len(yi)
    n = len(xi)

    ak = a0
    bk = b0

    ak1 = ak - (gamma * sum(map(lambda x, y: x * (ak * x + bk - y), xi, yi)) / n)
    bk1 = bk - (gamma * sum(map(lambda x, y: (ak * x + bk - y), xi, yi)) / n)

    # Si optimisation donne un moins bon resultat que moindre_carre, c'est que
    # l'intervalle d'erreur (0.001) est trop grand : il faudrait le baisser pour plus de precision.
    while abs(J(xi, yi, ak1, bk1) - J(xi, yi, ak, bk)) >= 0.001:
        ak = ak1
        bk = bk1

        ak1 = ak - (gamma * sum(map(lambda x, y: x * (ak * x + bk - y), xi, yi)) / n)
        bk1 = bk - (gamma * sum(map(lambda x, y: (ak * x + bk - y), xi, yi)) / n)

    return ak1, bk1


def rmse(yi, approx_yi):
    """Racine de l'erreur quadratique moyenne entre yi et approx_yi."""
    return np.sqrt(sum(map(lambda y, approx_y: (approx_y - y) ** 2, yi, approx_yi)) / len(yi))


def coef_determination(yi, approx_yi):
    """Ratio SS_reg / SS_tot (equivalent a R^2 en moindres carres lineaires)."""
    means = sum(yi) / len(yi)
    return sum(map(lambda approx_y: (approx_y - means) ** 2, approx_yi)) / sum(
        map(lambda y: (y - means) ** 2, yi)
    )


def generation_nuage_de_point_aleatoire(n, a, b):
    """Genere n points (xi, yi) autour de y = a*x + b avec un bruit uniforme."""
    xi = []
    yi = []
    for i in range(n):
        x = np.random.uniform(0, 1)
        xi.append(x)
        yi.append(a * x + b + np.random.uniform(0, 1) / 10)
    return xi, yi


def data():
    """Jeu de donnees : temperatures T (en °C) et nombres de ventes associes."""
    T = [14.2, 16.4, 11.9, 15.2, 18.5, 22.1, 19.4, 25.1, 23.4, 18.1, 22.6, 17.2]
    nb_vente = [215, 325, 185, 322, 406, 522, 412, 614, 544, 421, 445, 408]
    return T, nb_vente


def test_point():
    """Compare moindres carres et optimisation sur un nuage synthetique [0, 1]."""
    xi, yi = generation_nuage_de_point_aleatoire(100, 1, 0.3)

    abscisse = np.linspace(0, 1, 1000)
    a1, b1 = moindre_carre(xi, yi)
    print(a1, b1)
    f = list(map(lambda x: a1 * x + b1, abscisse))

    # gamma mis aleatoirement ici de sorte que ca marche le mieux
    a2, b2 = optimisation(xi, yi, 0.1)
    print(a2, b2)
    g = list(map(lambda x: a2 * x + b2, abscisse))

    plt.scatter(xi, yi, color="#4C566A")
    plt.plot(abscisse, f, color="#D08770")
    plt.plot(abscisse, g, color="#A3BE8C", linestyle="--")
    plt.savefig("nuage.png", dpi=150, bbox_inches="tight")
    plt.close()


def test_glace():
    """Compare les deux modeles sur data(), sauvegarde glace.png et affiche Q3/Q4/Q5."""
    xi, yi = data()

    abscisse = np.linspace(5, 30, 1000)
    a1, b1 = moindre_carre(xi, yi)
    f = list(map(lambda x: a1 * x + b1, abscisse))

    # gamma mis aleatoirement ici ; si optimisation est moins bon que moindre_carre,
    # l'intervalle d'erreur est trop grand et il faudrait le baisser pour un truc plus precis.
    a2, b2 = optimisation(xi, yi, 0.00001)
    g = list(map(lambda x: a2 * x + b2, abscisse))

    plt.scatter(xi, yi, color="#2E3440")
    plt.plot(abscisse, f, color="#BF616A")
    plt.plot(abscisse, g, color="#5E81AC", linestyle="--")
    plt.savefig("glace.png", dpi=150, bbox_inches="tight")
    plt.close()

    # Question 3 : metriques d'evaluation
    approx_yi1 = list(map(lambda x: a1 * x + b1, xi))
    approx_yi2 = list(map(lambda x: a2 * x + b2, xi))
    print("MC  :", rmse(yi, approx_yi1), coef_determination(yi, approx_yi1))
    print("OPT :", rmse(yi, approx_yi2), coef_determination(yi, approx_yi2))

    # Question 4 : estimations brutes pour 13, 20 et 27 °C
    for x in (13, 20, 27):
        print(int(a1 * x + b1))

    # Question 5 : ajustement a partir d'une observation (470 a 21 °C)
    pred_21 = a1 * 21 + b1
    ecart = 470 - pred_21
    ratio = 470 / pred_21
    for x in (13, 20, 27):
        print("decalage", x, ":", int((a1 * x + b1) + ecart), "ratio", x, ":", int((a1 * x + b1) * ratio))


test_point()
test_glace()