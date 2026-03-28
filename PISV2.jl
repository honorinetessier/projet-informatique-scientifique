using DataStructures

#sturcture Cord pour gérer les coordonnées 
struct Cord  
    x::Int64
    y::Int64
end 


#structure qui représente un robot, chaque robot aura un identifiant différent 
struct Robot 
    ID::Int64
    t::Int64
    D::Cord
    A::Cord
end

#structure intervalle tel que la valeur deb est incluse et la valeur fin est exclu
struct Intervalle
    deb::Int64
    fin::Int64
end

#structure noeud qui sera utilisé dans A* 
struct Noeud 
    pos::Cord
    temps::Int64
end


#cette structure sera utiles pour détecter efficacement les swaps et collisions
#on aurait pu se passer de aretes, mais la détection de swap sera plus facile et efficaces avec 
struct Reservation 
    i_sur::Dict{Cord,Vector{Intervalle}} #position du robot -> vecteur d'intervalle
    aretes::Dict{Tuple{Cord,Cord},Vector{Intervalle}} #position de départ - position arrivé -> vecteur d'intervalle 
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
function dicho_ind_i(V::Vector{Intervalle},t::Int64)
    gauche = 1
    droite = length(V)
    while gauche<=droite
        milieu = (gauche+droite)/2
        inter=V[milieu]
        if t<inter.deb
            droite = milieu -1
        elseif t>inter.gauche 
            gauche=milieu + 1
        else 
            return milieu,ind
        end
    end
    return nothing
end

#pareil qu'au dessus mais retourne juste l'intervalle et plus l'indice de l'intervalle
function dicho_i(V::Vector{Intervalle},t::Int64)
    gauche = 1
    droite = length(V)
    while gauche<=droite
        milieu = (gauche+droite)/2
        inter=V[milieu]
        if t<inter.deb
            droite = milieu -1
        elseif t>inter.gauche 
            gauche=milieu + 1
        else 
            return inter
        end
    end
    return nothing
end



#fonction collision qui vérifie si pour un temps t et une position, la place est libre 
function est_collision(pos::Cord,t::Int64,reserv::Reservation,c::Float64)
    if !haskey(reserv.i_sur,pos)
        reserv.i_sur[pos]=Intervalle(0,Inf)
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
function est_swap(u::Cord,v::Cord,t::Int64,reserv::Reservation) #on veut aller de u -> v donc on regarde de v -> u 
    if !haskey(reserv.arete,(v,u))
        return false
    end 
    V=reserv.arete(v,u)
    I=dicho_i(V,t)
    if I === nothing
        return false
    end
    return true
end


#fonction modif_reservation qui modifie la reservation en fonction d'un vecteur de noeud (qui représente en faite)
function modif_reservation(reserv::Reservation,chemin::Vector{Noeud})
    for n in chemin 
        t=n.temps
        
end
