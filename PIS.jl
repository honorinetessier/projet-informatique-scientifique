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
println("hello world !") 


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



if length(ARGS) < 1
    println("il manque la map en argument")
    exit()
end

name_map = ARGS[1]
m = lire_map(name_map)
print(m)
