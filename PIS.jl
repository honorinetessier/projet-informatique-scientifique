using DataStructures

#= projet d'informatique scientifique 
gestion du git :

1) mettre à joue le git 
- git add .
- git commit -m "message"
- git push 

2) mettre à jour mon dossier depuis le git
- git pull origin main

3) vérifier l'état du projet
- git status 

4) historique des commits 
- git log --oneline
=#


#= PARTIE 1 (40h)
-prise en main du langage Julia
-regard fouillé sur des qustions relarives à la performance d'un code Julia
-conception de votre réponse à la problèmatique d'étude
-mise en oeuvre de votre réponse sous la forme d'une solution logicielle
-validation technique appuyée par l'élaboration de tests


    PARTIE 2 (35h)
-adapatation de votre production au regard de l'évolution qui sera dévoillée à la mi-parcours
-receuil des données dans la collection indiquée pour vos expérimentations numériques
-campagne rigoureuse d'expérimentations numériques des algorithmes mis en oeuvre
-analyse et discussions des différentes approches et version d'algorithmes développés et évalués au regard des expérimentations numériques
-élaboration du matériel pour la défense (modalités exposées à mis-parcours)
=#


#objectif : créer une matrice à partir de la map ou chaque case contient un symbole 
#https://www.geeksforgeeks.org/julia/opening-and-reading-a-file-in-julia/ --- lecture de fichier 
#https://en.wikibooks.org/wiki/Introducing_Julia/Dictionaries_and_sets --- dictionnaire
#https://docs.julialang.org/en/v1/base/strings/?utm_source=chatgpt.com --- string pour traintement de texte 


#sturcture Tuple pour gérer les coordonnées 
struct Coord  
    x::Int64
    y::Int64
end 

#fonction lire_map qui créer une matrice des coûts à partir d'un fichier map
function lire_map(fichier)
    height = 0
    width = 0
    line = 0
    m = nothing

    dic_cout = Dict(
        '.'=>1,
        '@'=>Inf,
        'T'=>Inf,
        'S'=>5,
        'W'=>8,
        ' '=>1
    )

    open(fichier) do f
        while !eof(f)
            s = readline(f)
            if startswith(s,"height")
                height = parse(Int, split(s," ")[2])
            elseif startswith(s,"width")
                width = parse(Int, split(s," ")[2])
            elseif startswith(s,"map")
                m = zeros(Float64, height, width)
            elseif m !== nothing
                line += 1
                for i in 1:width
                    m[line,i] = get(dic_cout,s[i],1)
                end
            end
        end
    end

    return m
end


#fonction BFS , utulisation de stack pour implémenter la pile 
#https://juliacollections.github.io/DataStructures.jl/v0.9/stack_and_queue.html
#https://fr.linkedin.com/pulse/cours-de-julia-9-les-tableaux-maxime-forriez-ph-d-vazsc cours tableaux 
function BFS(fname::String, D::Coord, A::Coord)
    map = lire_map(fname)
    #test si les coordonnées sont des zones impossibles
    if map[D.x,D.y]==Inf || map[A.x,A.y]==Inf
        println("zone de départ ou d'arrivé impossible ! ")
        return nothing
    end

    visite = zeros(Int, size(map))
    Q = Queue{Coord}()
    enqueue!(Q, D)
    visite[D.x, D.y] = 1
    parent = Dict{Coord, Coord}()
    nb_visite = 0

    while !isempty(Q)
        courant = dequeue!(Q)
        nb_visite += 1

        if courant == A
            break
        end

        voisin = [Coord(courant.x, courant.y-1),
                  Coord(courant.x-1, courant.y),
                  Coord(courant.x, courant.y+1),
                  Coord(courant.x+1, courant.y)]

        filter!(v -> 1 <= v.x <= size(map,1) && 1 <= v.y <= size(map,2), voisin)

        for v in voisin
            if map[v.x, v.y] != Inf && visite[v.x, v.y] != 1
                visite[v.x, v.y] = 1
                parent[v] = courant
                enqueue!(Q, v)
            end
        end
    end

    if visite[A.x, A.y] == 0
        println("aucun chemin trouvé :(")
        return nothing
    end

    chemin = Vector{Coord}()
    courant = A
    while courant != D
        push!(chemin, courant)
        courant = parent[courant]
    end
    push!(chemin, D)

    s = ""
    d = 0
    for i in chemin
        s = string(i) * " -> " * s
        d += 1
    end
    s = s[1:end-3] #pour enlever la dernière fleche 

    println("- Distance ", string(D), "->", string(A), " : ", d-1)
    println("- Mesure de l'activité de l'algorithme : ", nb_visite)
    println("- Chemin ", string(D), "->", string(A), " : ", s)
end

#fonction main avec le nom du chemin du fichier contenant la map
function main() 
   BFS("test.map",Coord(6,10),Coord(7,5))
end
