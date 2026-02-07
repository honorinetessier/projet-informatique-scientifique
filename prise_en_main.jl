#1 ARRAY ET VECTOR

A = Array{Int64}(undef,8)
println(A)

V = Vector{Float64}(undef,5)
println(V)

v = [1,2,3]
println(v)

m= [1 2 3 ;
    4 5 6 ]
println(m)

zer = zeros(Int64, 10)
sept = fill(7,2)
println(zer)
println(sept)



#2 RAND

x=rand() #retourne un nombre aléatoire entre 0 et 1
println(x)

y=rand(1:10) #retourne un entier aléatoire entre 1 et 10
println(y)

v_rand = rand(5) #créer un vecteur de 5 nombre aléatoire entre 0 et 1
println(v_rand)

m_rand = rand(3,4) #créer une matrice 3*4 de nombre aléatoire entre 0 et 1
println(m_rand)

tab=["pomme","banane","clémentine"]
println(rand(tab)) #tire aléatoirement dans tab 



#3 LES STRUCTURES

struct Personne
    nom::String
    prenom::String
    age::Int
end

p=Personne("Casse","Mattia",22)
println(p)
println(p.nom," ",p.prenom," à ",p.age," ans !")

