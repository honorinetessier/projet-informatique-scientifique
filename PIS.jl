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
struct Cord  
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


#fonction BFS , utulisation de Queue pour implémenter la file 
#https://juliacollections.github.io/DataStructures.jl/v0.9/stack_and_queue.html
function BFS(fname::String, D::Cord, A::Cord)
    map = lire_map(fname)
    #test si les coordonnées sont des zones impossibles
    if map[D.x,D.y]==Inf || map[A.x,A.y]==Inf
        println("zone de départ ou d'arrivé impossible ! ")
        return nothing
    end
    

    visite = zeros(Int, size(map))
    Q = Queue{Cord}()
    enqueue!(Q, D)
    visite[D.x, D.y] = 1
    parent = Dict{Cord, Cord}()
    nb_visite = 0

    while !isempty(Q)
        courant = dequeue!(Q)
        nb_visite += 1

        if courant == A
            break
        end

        voisin = [Cord(courant.x, courant.y-1),
                  Cord(courant.x-1, courant.y),
                  Cord(courant.x, courant.y+1),
                  Cord(courant.x+1, courant.y)]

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

    chemin = Vector{Cord}()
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

    cout = 0
    for cord in chemin 
        cout += map[cord.x,cord.y]
    end 

    println("- Distance ", string(D), "->", string(A), " : ", d-1)
    println("- Coût : ",cout)
    println("- Mesure de l'activité de l'algorithme : ", nb_visite)
    println("- Chemin ", string(D), "->", string(A), " : ", s)
end

#fonction dijkstra
#https://juliacollections.github.io/DataStructures.jl/latest/priority-queue/ documentation pour le tas min
function Dijkstra(fname::String, D::Cord, A::Cord)
    map=lire_map(fname)

    if map[D.x,D.y]==Inf || map[A.x,A.y]==Inf
        println("zone de départ ou d'arrivé impossible ! ")
        return nothing
    end

    dist_a = Inf

    
    #pour la distance comme il faut récupérer le minimum il est plus intéressant d'utiliser un tas min (de la bibli datastructures )
    pq=PriorityQueue{Cord,Float64}() #on met pas Int car Inf
    for i in 1:size(map,1)
        for j in 1:size(map,2)
            pq[Cord(i,j)]= Inf
        end
    end
    
    permanent=fill(false,size(map))
    precedent=Dict{Cord,Cord}()

    pq[D]=0
    nb_visite=0
    
    while !isempty(pq) #ici on ne fait pas de while false in permanant car cela teste toute la matrice à chaque itération ce qui est beaucoup trop lourd
        (u,c_u) = peek(pq) #on fait sinon on ne peux plus accéder au cout 
        dequeue!(pq)
        
        if permanent[u.x, u.y] == false  # traiter seulement si non permanent
            if c_u == Inf
                break
            end
            
            permanent[u.x, u.y] = true
            nb_visite += 1
            
            if u == A
                dist_a = c_u
                break
            end
            
            voisin = [Cord(u.x, u.y-1),
                    Cord(u.x-1, u.y),
                    Cord(u.x, u.y+1),
                    Cord(u.x+1, u.y)]
            
            filter!(v -> 1 <= v.x <= size(map,1) && 1 <= v.y <= size(map,2), voisin)
            filter!(v -> permanent[v.x, v.y] == false, voisin)
            filter!(v -> map[v.x, v.y] != Inf, voisin)
            
            for v in voisin
                nouveau_cout = c_u + map[v.x, v.y]
                if nouveau_cout < pq[v]
                    pq[v] = nouveau_cout
                    precedent[v] = u
                end
            end

        end
    end


    if dist_a==Inf
        println("aucun chemin trouvé :(")
        return nothing
    end

    chemin = Vector{Cord}()
    courant = A
    while courant != D
        push!(chemin, courant)
        courant = precedent[courant]
    end
    push!(chemin, D)

    s = ""
    d = 0
    for i in chemin
        s = string(i) * " -> " * s
        d += 1
    end
    s = s[1:end-3] 

   
    println("- Distance ", string(D), "->", string(A), " : ", d-1)
    println("- Coût : ",dist_a)
    println("- Mesure de l'activité de l'algorithme : ", nb_visite)
    println("- Chemin ", string(D), "->", string(A), " : ", s)

end

#fonction A* 
function Astar(fname::String, D::Cord, A::Cord)
    if D.x == A.x && D.y == A.y
        println("- Distance : 0")
        println("- Activité : 0")
        println("- Chemin : ", string(D))
        return nothing
    end
    
    map = lire_map(fname)
    
    if map[D.x,D.y] == Inf || map[A.x,A.y] == Inf
        println("zone de départ ou d'arrivé impossible ! ")
        return nothing
    end
    
    dist_a = Inf #stocke le coup final 
    g = fill(Inf, size(map)) #matrice des couts réelle depuis le départ
    g[D.x, D.y] = 0.0
    
    pq = PriorityQueue{Cord, Float64}() #stocke les positions à explorer
    for i in 1:size(map,1)
        for j in 1:size(map,2)
            pq[Cord(i,j)] = Inf
        end
    end
    
    permanent = fill(false, size(map)) #matrice des noeuds déjà traité 
    precedent = Dict{Cord, Cord}() #pour reconstruire le chemin
    pq[D] = h(D, A)
    nb_visite = 0
    
    while !isempty(pq)
        (u, c_u) = peek(pq)
        dequeue!(pq)
        
        if permanent[u.x, u.y] == false #on vérifie que le noeuds ne soit pas déjà traité
            if g[u.x, u.y] == Inf  #si le cout est toujours inf c'est que tous les noeuds restant sont inaxessible 
                break 
            end
            
            permanent[u.x, u.y] = true #on marque u comme traité 
            nb_visite += 1
            
            if u == A
                dist_a = g[u.x, u.y] 
                break
            end
            
            voisin = [Cord(u.x, u.y-1),
                      Cord(u.x-1, u.y),
                      Cord(u.x, u.y+1),
                      Cord(u.x+1, u.y)]
            
            filter!(v -> 1 <= v.x <= size(map,1) && 1 <= v.y <= size(map,2), voisin)
            filter!(v -> permanent[v.x, v.y] == false, voisin)
            filter!(v -> map[v.x, v.y] != Inf, voisin)
            
            for v in voisin
                nouveau_cout = g[u.x, u.y] + map[v.x, v.y]   #calcul du cout de u à v
                
                if nouveau_cout < g[v.x, v.y]  #on met à jour le nouveau cout si c'est mieux 
                    g[v.x, v.y] = nouveau_cout  
                    pq[v] = nouveau_cout + h(v, A)
                    precedent[v] = u
                end
            end
        end
    end
    
    if dist_a == Inf
        println("aucun chemin trouvé :(")
        return nothing
    end
    
    chemin = Vector{Cord}()
    courant = A
    while courant != D
        push!(chemin, courant)
        courant = precedent[courant]
    end
    push!(chemin, D)
    
    
    s = ""
    d = 0
    for i in chemin
        s = string(i) * " -> " * s
        d += 1
    end
    s = s[1:end-4]
    
    println("- Distance ", string(D), "->", string(A), " : ", d-1)
    println("- Coût : ",dist_a)
    println("- Mesure de l'activité de l'algorithme : ", nb_visite)
    println("- Chemin ", string(D), "->", string(A), " : ", s)
end

#fonction glouton 
function Glouton(fname::String, D::Cord, A::Cord)
    if D.x == A.x && D.y == A.y
        println("- Distance : 0")
        println("- Activité : 0")
        println("- Chemin : ", string(D))
        return nothing
    end
    
    map = lire_map(fname)
    
    if map[D.x,D.y] == Inf || map[A.x,A.y] == Inf
        println("zone de départ ou d'arrivé impossible ! ")
        return nothing
    end
    
    dist_a = Inf
    g = fill(Inf, size(map))
    g[D.x, D.y] = 0.0
    
    pq = PriorityQueue{Cord, Float64}()
    for i in 1:size(map,1)
        for j in 1:size(map,2)
            pq[Cord(i,j)] = Inf
        end
    end
    
    permanent = fill(false, size(map))
    precedent = Dict{Cord, Cord}()
    pq[D] = h(D, A)
    nb_visite = 0
    
    while !isempty(pq)
        (u, c_u) = peek(pq)
        dequeue!(pq)
        
        if permanent[u.x, u.y] == false
            if g[u.x, u.y] == Inf 
                break
            end
            
            permanent[u.x, u.y] = true
            nb_visite += 1
            
            if u == A
                dist_a = g[u.x, u.y]  
                break
            end
            
            voisin = [Cord(u.x, u.y-1),
                      Cord(u.x-1, u.y),
                      Cord(u.x, u.y+1),
                      Cord(u.x+1, u.y)]
            
            filter!(v -> 1 <= v.x <= size(map,1) && 1 <= v.y <= size(map,2), voisin)
            filter!(v -> permanent[v.x, v.y] == false, voisin)
            filter!(v -> map[v.x, v.y] != Inf, voisin)
            
            for v in voisin
                nouveau_cout = g[u.x, u.y] + map[v.x, v.y]  
                
                if nouveau_cout < g[v.x, v.y]  
                    g[v.x, v.y] = nouveau_cout  
                    pq[v] =  h(v, A)
                    precedent[v] = u
                end
            end
        end
    end
    
    if dist_a == Inf
        println("aucun chemin trouvé :(")
        return nothing
    end
    
    chemin = Vector{Cord}()
    courant = A
    while courant != D
        push!(chemin, courant)
        courant = precedent[courant]
    end
    push!(chemin, D)
    
    s = ""
    d = 0
    for i in chemin
        s = string(i) * " -> " * s
        d += 1
    end
    s = s[1:end-4]
    
    println("- Distance ", string(D), "->", string(A), " : ", d-1)
    println("- Coût : ",dist_a)
    println("- Mesure de l'activité de l'algorithme : ", nb_visite)
    println("- Chemin ", string(D), "->", string(A), " : ", s)
    println("fini")
end



#fonction heuristique pour l'algo A* et glouton 
function h(D::Cord,A::Cord)
    return abs(D.x-A.x)+abs(D.y-A.y)
end


#fonction main avec le nom du chemin du fichier contenant la map pour test 

function main() 
    #Glouton("test.map",Cord(1,4),Cord(10,1))


    Astar("test.map",Cord(10,1),Cord(5,2))
  #Astar("map/dao-map/brc101d.map",Cord(279,1),Cord(476,25))
end
