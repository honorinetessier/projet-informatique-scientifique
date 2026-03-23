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

#cette structure sera utiles pour détecter efficacement les swaps et collisions
#on aurait pu se passer de aretes, mais la détection de swap sera plus facile et efficaces avec 
struct Reservation 
    noeuds::Dict{Cord,Vector{Tuple(Int64,Int64)}} #position du robot - tableau de temps et id du robot
    aretes::Dict{Tuple{Cord,Cord,Int64},Int64} #position de départ - position arrivé - temps de départ - id du robot 
end

#FONCTIONS AUXILIAIRES -------------------------------------------------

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


#fonction est_occupe_noeud qui vérifie si un noeud est occupé en un temps donnée
function est_occupe_noeud(pos::Cord,t::Int64,reserv::Reservation)
    if !hashkey(reserv.noeuds,pos)
        return false
    end
    for (temps,id) in reserv.noueds[pos]
        if t==temps
            return true
        end
    end
    return false
end 

#fonction est_swap qui vérifie si un swap se produit avec les coordonnées et temps donné
#ici on veut faire u->v en temps t donc on regarde s'il y a v->u en temps t
function est_swap(u::Cord,v::Cord,t::Int64,reserv::Reservation)
    if hashkey(reserv.aretes ,(v,u,t))
        return true
    end
    return false
end