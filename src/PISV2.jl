using DataStructures

#sturcture Cord pour gérer les coordonnées 
struct Cord  
    x::Int64
    y::Int64
end 


#structure qui représente un robot, chaque robot aura un identifiant différent 
struct Robot 
    ID::Int64
    t::Float64
    D::Cord
    A::Cord
end

#structure intervalle tel que la valeur deb est incluse et la valeur fin est exclu
struct Intervalle
    deb::Float64
    fin::Float64
end

#structure noeud qui sera utilisé dans A* 
struct Noeud 
    pos::Cord
    temps::Float64
end


#cette structure sera utiles pour détecter efficacement les swaps et collisions
#on aurait pu se passer de aretes, mais la détection de swap sera plus facile et efficaces avec 
struct Reservation 
    i_sur::Dict{Cord,Vector{Intervalle}} #position du robot -> vecteur d'intervalle
    aretes::Dict{Tuple{Cord,Cord},Vector{Intervalle}} #position de départ - position arrivé -> vecteur d'intervalle 
end
#constructeur pour reservation
function Reservation()
    return Reservation(
        Dict{Cord,Vector{Intervalle}}(),
        Dict{Tuple{Cord,Cord},Vector{Intervalle}}()
    )
end
    


#FONCTIONS AUXILIAIRES -------------------------------------------------

#fonction lire_map qui créer une matrice des coûts à partir d'un fichier map
function lire_map(fichier::String)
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


#fonction de recherche dichotomique qui en fonction d'un vecteur d'intervalle et d'un temps t, retourne l'intervalle qui contient t s'il existe et l'indice de l'intervalle dans le tableau
function dicho_ind_i(V::Vector{Intervalle},t::Float64)
    gauche = 1
    droite = length(V)
    while gauche<=droite
        milieu = div(gauche+droite, 2)
        inter=V[milieu]
        if t<inter.deb
            droite = milieu -1
        elseif t>=inter.fin 
            gauche=milieu + 1
        else 
            return milieu,inter
        end
    end
    return nothing
end

#pareil qu'au dessus mais retourne juste l'intervalle et plus l'indice de l'intervalle
function dicho_i(V::Vector{Intervalle},t::Float64)
    gauche = 1
    droite = length(V)
    while gauche<=droite
        milieu = div(gauche+droite, 2)
        inter=V[milieu]
        if t<inter.deb
            droite = milieu -1
        elseif t>=inter.fin 
            gauche=milieu + 1
        else 
            return inter
        end
    end
    return nothing
end



#fonction collision qui vérifie si pour un temps t et une position, la place est libre 
function est_collision(pos::Cord,t::Float64,reserv::Reservation,c::Float64)
    if !haskey(reserv.i_sur,pos)
        reserv.i_sur[pos] = [Intervalle(0, Inf)]
        return false
    end
    V=reserv.i_sur[pos]
    I=dicho_i(V,t)
    if I === nothing
        return true
    elseif t+c>I.fin
        return true
    end
    return false
end


#fonction swap qui retourne vrai s'il y a un swap entre la position u et la position v, 
function est_swap(u::Cord,v::Cord,t::Float64,reserv::Reservation) #on veut aller de u -> v donc on regarde de v -> u 
    if !haskey(reserv.aretes,(v,u))
        return false
    end 
    V=reserv.aretes[(v,u)]
    I=dicho_i(V,t)
    if I === nothing
        return false
    end
    return true
end


#fonction insérer intervalle, qui prenant remplace l'intervalle à l'indice ind par les deux autres intervalles (on coupe l'intervalle de base en 2 tout en enlevant le temps de 
#passage du robot)
function inserer_intervalle!(V::Vector{Intervalle},I1::Intervalle,I2::Intervalle,ind::Int64)
    V[ind]=I1
    insert!(V,ind+1,I2)
end



#fonction modif_reservation qui modifie la reservation en fonction d'un vecteur de noeud (qui représente le chemin du dernier robot)
function modif_reservation!(reserv::Reservation,chemin::Vector{Noeud},map::Matrix{Float64})
    D = chemin[1].pos
    A = chemin[end].pos

    for i in 1:length(chemin)-1
        n=chemin[i]
        next_n=chemin[i+1]
        t=n.temps
        pos=n.pos
        c=map[pos.x, pos.y]

        if pos == D || pos == A  #ici on ne traite plus les portes sinon cela créer des colisions et si deux robots doivent aller au même endroit 
            continue
        end

        if !haskey(reserv.i_sur, pos)
            reserv.i_sur[pos] = [Intervalle(0, Inf)]
        end
        
        ind,I = dicho_ind_i(reserv.i_sur[pos],t)

        if t == I.deb && t + c == I.fin
            deleteat!(reserv.i_sur[pos], ind)
        elseif t == I.deb
            reserv.i_sur[pos][ind] = Intervalle(t + c, I.fin)
        elseif t + c == I.fin
            reserv.i_sur[pos][ind] = Intervalle(I.deb, t)
        else
            I1 = Intervalle(I.deb, t)
            I2 = Intervalle(t + c, I.fin)
            inserer_intervalle!(reserv.i_sur[pos], I1, I2, ind)
        end

        cle = (pos, next_n.pos)
        if !haskey(reserv.aretes, cle)
            reserv.aretes[cle] = Vector{Intervalle}()
        end
        push!(reserv.aretes[cle], Intervalle(t, t + c))

    end
end

#fonction heuristique pour l'algo A* et glouton 
function h(D::Cord,A::Cord)
    return abs(D.x-A.x)+abs(D.y-A.y)
end


function afficher_map(m::Matrix{String})
    for i in 1:size(m, 1)
        for j in 1:size(m, 2)
            print(rpad(m[i,j], 4)) #rppad complète chaque cellule de la matrice avec des espaces pour atteindre une longueur donnée (4 ici)
        end
        println()
    end
end

#fonctions principales ---------------------------------------------


function Astar(robot::Robot,reserv::Reservation,map::Matrix{Float64})
    D=robot.D
    A=robot.A
    t_dep=robot.t

    if D.x == A.x && D.y == A.y
        println("- Distance : 0")
        println("- Activité : 0")
        println("- Chemin : ", string(D))
        return nothing
    end
    if map[D.x,D.y] == Inf || map[A.x,A.y] == Inf
        println("zone de départ ou d'arrivé impossible ! ")
        return nothing
    end

    g=Dict{Noeud,Float64}() #ici on stocke les cout réel depuis le départ
    pq=PriorityQueue{Noeud,Float64}() #noeud à visiter avec priorité g(n) + h(n)
    permanent=Set{Noeud}() #ensemble des noeuds déjà traité
    precedent=Dict{Noeud,Noeud}() #pour reconstruire le chemin à la fin 
    noeud_arr=nothing #test si on a pas trouvé de chemin à la fin de la boucle 

    n_dep=Noeud(D,t_dep)
    g[n_dep]=0
    pq[n_dep]=h(D,A)  #car g = 0

    while !isempty(pq)
        (u, c_u) = peek(pq)
        dequeue!(pq)
        
        if !(u in permanent)
            if (!haskey(g,u)) || (g[u] == Inf )
                break
            end
            
            push!(permanent,u)
            
            if u.pos == A
                noeud_arr=u 
                break
            end
            
            voisin = [Cord(u.pos.x, u.pos.y-1),
                      Cord(u.pos.x-1, u.pos.y),
                      Cord(u.pos.x, u.pos.y+1),
                      Cord(u.pos.x+1, u.pos.y)]
            
            filter!(v -> 1 <= v.x <= size(map,1) && 1 <= v.y <= size(map,2), voisin) #on enlève si on sort de la map
            filter!(v -> map[v.x, v.y] != Inf, voisin) #on enlève si cout est infini, donc position impossible à atteindre
            
            for v in voisin
                cout_deplacement=map[v.x,v.y]
                t_arr=u.temps + cout_deplacement
                nouveau_cout = g[u] + cout_deplacement
                
                
                est_collision(v, t_arr, reserv, cout_deplacement) && continue
                est_swap(u.pos, v, u.temps, reserv) && continue


                noeud_v=Noeud(v,t_arr)
                if !haskey(g,noeud_v) || nouveau_cout<g[noeud_v] #soit le noeud n'a jamais été visité soit son nouveau cout est plus interessant 
                        g[noeud_v]=nouveau_cout
                        pq[noeud_v]=nouveau_cout + h(v,A)
                        precedent[noeud_v]=u
                end

            end
        end
    end

    if noeud_arr === nothing
        println("aucun chemin trouvé :(")
        return nothing
    else 
        println("temps du robot ",robot.ID," : ",noeud_arr.temps)
    end


    visual=fill(".",size(map))#si le robot revient sur ses pas les anciens temps sur la matrice seront effacés, le robot ne fait pas de sur place
    chemin=Vector{Noeud}()
    courant = noeud_arr
    while courant!=n_dep #on reconstruit le chemin
        push!(chemin,courant)
        visual[courant.pos.x,courant.pos.y]=string(courant.temps)
        courant=precedent[courant] 
    end
    push!(chemin, n_dep)
    visual[n_dep.pos.x,n_dep.pos.y]=string(n_dep.temps)
    reverse!(chemin)
    return chemin,visual
end

#fait A* robot par robot, met à jour les intervalles sur (collisions) et aretes (swap) apres chaque robot 
function SIPP(fname::String,R::Vector{Robot})
    map=lire_map(fname)
    sort!(R,by = r -> r.t) #on trie par temps pour traité les robots qui arrive en premier avant
    route = Dict{Int64,Vector{Noeud}}() #stock pour chaque robot (identifiant) le vecteur de noeuds représentant le chemin du robot
    reserv=Reservation()

    for robot in R
        result = Astar(robot,reserv,map) #on récupère la matrice et le vecteur du chemin 
        if result  !== nothing
            chemin,visual = result
            println("chemin du robot : ",robot.ID)
            afficher_map(visual)
            route[robot.ID] = chemin
            modif_reservation!(reserv,chemin,map)
        else
            println("chemin du robot: ",robot.ID, "impossible à trouver")
        end
    end

    return route
    
end


function main()
    #test sans collision sur map test1
    #=
    r1 = Robot(1,0,Cord(1,19),Cord(11,19))
    r2 = Robot(2,0,Cord(1,34),Cord(1,14))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    route=SIPP("test/test1.map",R)
    print(route)
    =#

    #test avec collision sur map test1
    #=
    r1 = Robot(1,0,Cord(1,19),Cord(11,19))
    r2 = Robot(2,2,Cord(11,19),Cord(1,19))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    route=SIPP("test/test1.map",R)
    print(route)
    =#

    #test avec swap sur map test1
    #=
    r1 = Robot(1,1,Cord(1,19),Cord(11,19))
    r2 = Robot(2,2,Cord(11,19),Cord(1,19))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    route=SIPP("test/test1.map",R)
    print(route)
    =#

    #test avec collision sur map test2
    #=
    r1 = Robot(1,0,Cord(1,19),Cord(11,19))
    r2 = Robot(2,2,Cord(11,19),Cord(1,19))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    route=SIPP("test/test2.map",R)
    print(route)
    =#

    #test avec swap sur map test2
    #=
    r1 = Robot(1,1,Cord(1,19),Cord(11,19))
    r2 = Robot(2,2,Cord(11,19),Cord(1,19))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    route=SIPP("test/test2.map",R)
    print(route)
    =#

    # test avec plusieurs robot sur map test1
    #=
    r1=Robot(1,0,Cord(1,19),Cord(11,19))
    r2=Robot(2,2,Cord(11,19),Cord(1,19))
    r3=Robot(3,1,Cord(11,14),Cord(1,34))
    r4=Robot(4,0,Cord(1,14),Cord(1,34))
    r5=Robot(5,1,Cord(1,34),Cord(1,14))
    r6=Robot(6,21,Cord(11,34),Cord(1,34))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    push!(R,r3)
    push!(R,r4)
    push!(R,r5)
    push!(R,r6)
    route = SIPP("test/test1.map",R)
    print(route)
    =#

    #test avec plusieurs robot sur map test2
    #=
    r1=Robot(1,0,Cord(1,19),Cord(11,19))
    r2=Robot(2,2,Cord(11,19),Cord(1,19))
    r3=Robot(3,1,Cord(11,14),Cord(1,34))
    r4=Robot(4,0,Cord(1,14),Cord(1,34))
    r5=Robot(5,1,Cord(1,34),Cord(1,14))
    r6=Robot(6,21,Cord(11,34),Cord(1,34))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    push!(R,r3)
    push!(R,r4)
    push!(R,r5)
    push!(R,r6)
    route = SIPP("test/test2.map",R)
    print(route)
    =#

    # test sur grande instance 
    #=
    r1=Robot(1,0,Cord(189,193),Cord(226,437))
    r2=Robot(2,0,Cord(226,437),Cord(189,193))
    R=Vector{Robot}()
    push!(R,r1)
    push!(R,r2)
    route=SIPP("test/theglaive.map",R)
    print(route)
    =#
end
