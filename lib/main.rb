require 'pry-byebug'
require 'colorize'
require 'json'

class Board
    def initialize
        reset_board
    end

    def reset_board
        @map = [
            [0, 0, 0, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0, 0, 0, 0],
        ]
        pieces = set_default_pieces
        pieces.each do |piece|
            @map[piece.pos[0]][piece.pos[1]] = piece
        end 
    end

    def prompt(msg,rules,blacklist=[])
        res = "";
        loop do
            puts(msg)
            user_input = gets.chomp.upcase
            if !!(user_input =~ rules) && !blacklist.include?(user_input)
                res = user_input
                break
            else
                msg = "Please choose a valid input \n"
            end
        end

        return res
    end

    def deselect_pieces
        @map.each_with_index do |row,rowind|
            row.each_with_index do |item,itemind|
                if item.class == Piece
                    item.marked = false
                    item.selected = false
                else
                    @map[rowind][itemind] = 0
                end
            end
        end
    end

    def mark_pieces(coords, piece)
        @map[piece.pos[0]][piece.pos[1]].selected = true
        coords.each do |c|
            x = c[0]
            y = c[1]

            if x >= 0 && y >= 0 && x <= 7 && y <= 7
                if @map[x][y].class == Piece
                    if @map[x][y].color != piece.color && piece.type != :pawn
                        @map[x][y].marked = true
                    end
                    break
                else
                    @map[x][y] = "mark"
                end
                
            end
        end
    end

    def switch_color(currentcolor,prev="")
        bgcolor = currentcolor
        if bgcolor == "cyan" || bgcolor == "yellow"
            bgcolor = switch_color(prev)
        else
            if bgcolor == "light_black" || bgcolor == "cyan" || bgcolor == "green"
                bgcolor = "red"
            else
                bgcolor = "light_black"
            end
        end

        return bgcolor

    end

    def display
        puts "\n"
        print "  | A | B | C | D | E | F | G | H"
        puts "\n"
        # print "  | -  | -  | -  | -  | -  | -  | -  | -  |"
        puts "\n"
        str = "";
        bgcolor = "light_black"
        prevcolor = "red"
        @map.each_with_index do |row,ind|
            bgcolor = switch_color(bgcolor,prevcolor)

            str += (ind+1).to_s + " "
            row.each do |item|
                content = "    ";
                if item.class == Piece
                    content = " #{item.icon.colorize(item.color)}  ";
                    if item.marked
                        prevcolor = bgcolor
                        bgcolor = "green"
                    elsif item.selected
                        prevcolor = bgcolor
                        bgcolor = "yellow"
                    end
                elsif item == "mark"
                    prevcolor = bgcolor
                    bgcolor = "cyan"
                end
                str += content.to_s.send("on_"+bgcolor)
                
                bgcolor = switch_color(bgcolor,prevcolor)
            end

            # Start spacer
            # str +="\n"
            # str += "  "
            # 8.times do |e|
            #     str += "     ".to_s.send("on_"+bgcolor)
            #     if bgcolor == "light_black"
            #         bgcolor = "red"
            #     else
            #         bgcolor = "light_black"
            #     end
            # end
            # End spacer

            str +="\n"
        end
        print str
        

    end

    def set_default_pieces
        positions = {
            # :king => [[0,7]],
            # :rook => [[3,0]],
            # :queen => [[0,4],[2,7],[2,0]],
            # :pawn => [[1,5],[1,6],[1,7],],
            # :bishop => [[2,2]],
            # :king => [[0,4]],
            # :queen => [[0,3]],

            :king => [[7,4]],
            :queen => [[7,3]],
            :rook => [[7,0],[7,7]],
            :bishop => [[7,2],[7,5]],
            :knight => [[7,1],[7,6]],
            # :pawn => [[6,0],[6,1],[6,2],[6,3],[6,4],[6,5],[6,6],[6,7]]

        }
        pieces = [];

        [0,1].each do |turn|
            color = :white
            if turn == 1
                color = :black
            end

            positions.each do |piece|
                piecename = piece[0]
                piecepos = piece[1]
                piecepos.each do |pos|
                    if turn == 1
                        pos = [(7-pos[0]),pos[1]]
                    end
                    pieces.push(Piece.new(piecename,color,pos))
                end
            end

        end

        return pieces
    end

    def key_to_coords(key)
        key = key.upcase.split("")
        letters = ("A".."H").to_a
        coords = [letters.find_index(key[0]), (key[1].to_i - 1)]
        coords = [coords[1],coords[0]]
        return coords
    end

    def select_piece(pos)
        coords = key_to_coords(pos)
        piece = @map[coords[0]][coords[1]]
        return piece
    end

    def move_piece(current_coords,new_coords)
        new_coords = key_to_coords(new_coords)
        # new_coords = key_to_coords([new_coords[0],new_coords[1]])
        piece = @map[current_coords[0]][current_coords[1]]
        piece.pos = [new_coords[0],new_coords[1]]
        @map[new_coords[0]][new_coords[1]] = piece
        @map[current_coords[0]][current_coords[1]] = 0
        endgoal = 0
        if piece.color == :black
            endgoal = 7
        end        

        if piece.type == :pawn && piece.pos[0] == endgoal
            rules = ["1","2","3","4"]  
            choice = prompt("Choose your promotion!\n 1 = queen\n 2 = rook\n 3 = bishop\n 4 = knight",rules)
            newtype = choice == "1" ? :queen : choice == "2" ? :rook : choice == "3" ? :bishop : :knight;
            piece.type = newtype
            # piece.type = :queen
        end
    end

    def get_available_places(piece,player,deselect = true)
        if deselect
            deselect_pieces
        end
        color = player
        if player.class == Player
            color = player.color
        end
        # returns array of "allowed" coordinates
        allowed = []
        up = :+
        down = :-
        # if piece.color == :black
        #     up = :-
        #     down = :+
        # end
        directions = {
            :top => [down,0],
            :topright => [down,up],
            :right => [0,up],
            :bottomright => [up,up],
            :bottom => [up,0],
            :bottomleft => [up,down],
            :left => [0,down],
            :topleft => [down,down]
        }

        x = piece.pos[0]
        y = piece.pos[1]
        currpos = piece.pos
        piece.selected = true
        case piece.type
        when :king
            tiles = 1
        when :queen
            tiles = 7
        when :rook
            tiles = 7
            directions = {:top => [down,0],:bottom => [up,0],:left => [0,down],:right => [0,up]}
        when :bishop
            tiles = 7
            directions = {:topright => [down,up],:bottomright => [up,up],:bottomleft => [up,down],:topleft => [down,down]}
        when :knight
            
            allowed = [[x-1,y-2,currpos],[x-2,y-1,currpos],[x-2,y+1,currpos],[x-1,y+2,currpos],[x+1,y+2,currpos],[x+2,y+1,currpos],[x+2,y-1,currpos],[x+1,y-2,currpos]]
            to_remove = []
            allowed.each_with_index do |coords,ind|
                x = coords[0]
                y = coords[1]
                if x >= 0 && y >= 0 && x <= 7 && y <= 7
                    if @map[x][y].class == Piece
                        if @map[x][y].color != color
                            @map[x][y].marked = true
                        end
                    else
                        @map[x][y] = "mark"                   
                    end
                else
                    # allowed.delete_at(ind)
                    to_remove.push(coords)
                end
            end
            allowed = allowed - to_remove
            return allowed

        when :pawn
            tiles = 1
            secondrow = 6
            directions = {:bottom => [down,0]}
            enemycol = :black

            if x <= 7 && y <= 7
                rightdiag = @map[x+1][y+1]
            end

            if x <= 7 && y >= 1
                leftdiag = @map[x+1][y-1]
            end


            if piece.color == :black
                secondrow = 1
                directions = {:top => [up,0]}
                if x >= 1 && y <= 7
                    rightdiag = @map[x-1][y+1]
                end
                if x >= 1 && y >= 1
                    leftdiag = @map[x-1][y-1]
                end
                enemycol = :white
            end
            if piece.pos[0] == secondrow
                tiles = 2
            end

            if rightdiag.class == Piece
                if rightdiag.color == enemycol
                    allowed.push(rightdiag.pos)
                    @map[rightdiag.pos[0]][rightdiag.pos[1]].marked = true

                end
            end

            if leftdiag.class == Piece
                if leftdiag.color == enemycol
                    allowed.push(leftdiag.pos)
                    @map[leftdiag.pos[0]][leftdiag.pos[1]].marked = true

                end
            end
            
            
            
        end
        directions.each do |d|
            x = piece.pos[0]
            y = piece.pos[1]

            changex = d[1][0]
            changey = d[1][1]
            newx = x
            newy = y
            tiles.times do |t|
                if changex != 0
                    newx = x.send(changex,t+1) 
                end
                
                if changey != 0
                    newy = y.send(changey,t+1) 
                end

                if newx >= 0 && newy >= 0 && newx <= 7 && newy <= 7
                    if @map[newx][newy].class == Piece
                        if @map[newx][newy].color != color && piece.type != :pawn
                            @map[newx][newy].marked = true
                            allowed.push([newx,newy,currpos])
                        end
                        break
                    else
                        @map[newx][newy] = "mark"
                        allowed.push([newx,newy,currpos])
                    end
                    
                end
            end
        end

        if piece.type == :king
            enemy_color = piece.color == :white ? :black : :white;
            # temporarily remove the king and get all enemy available positions.

            king_piece = piece
            @map[king_piece.pos[0]][king_piece.pos[1]] = 0
            enemy_movements = get_available_places_by_team(enemy_color)
            deselect_pieces if deselect
            

            # put the king back and get all king positions
            @map[king_piece.pos[0]][king_piece.pos[1]] = king_piece

            # remove any positions that occur in both arrays.
            to_delete = []
            allowed.each do |coord|
                # If/ this coord is an enemy piece and the king was to kill it, would he be checked? i/f yes. don't include this move.
                suspect = @map[coord[0]][coord[1]]
                if suspect != 0 && suspect != "mark"
                    if suspect.color != king_piece.color && suspect.color != :blocker
                        @map[coord[0]][coord[1]] = 0
                        enemy_movements = get_available_places_by_team(enemy_color)
                        if @map[coord[0]][coord[1]] == "mark"
                            @map[coord[0]][coord[1]] = suspect
                            deselect_pieces if deselect
                            next
                        else
                            @map[coord[0]][coord[1]] = suspect
                        end
                    end
                end
                matcher = enemy_movements.select {|c| c[0] == coord[0] && c[1] == coord[1]}
                if matcher.length > 0
                    to_delete.push(coord)
                end
            end
            allowed = allowed - to_delete
            mark_pieces(allowed, king_piece)

            # Thats the allowed moves for a king
        end

        return allowed
    end

    def get_all_available_places
        allowed = []
        all_pieces = find_team_pieces(:white)
        all_pieces = find_team_pieces(:black)
        all_pieces.each do |piece|
            coords = get_available_places(piece,piece.color,false)
            allowed.push(coords)
        end
        
        return allowed.flatten(1)
    end
    
    def get_available_places_by_team(player)
        allowed = []
        color = player
        if player.class == Player
            color = player.color
        end
        player_pieces = find_team_pieces(color)
        player_pieces.each do |piece|
            coords = get_available_places(piece,player,false)
            allowed.push(coords)
            # puts piece.type.to_s + " : " + piece.color.to_s
        end
        
        return allowed.flatten(1)
    end
    
    def is_checkmate(enemy_king)
        return_obj = {:res => false,:limited_moves => [], :msg => ""}
        attacking_color = :black
        if enemy_king.color == :black
            attacking_color = :white
        end

        enemy_king_pos = get_available_places(enemy_king,enemy_king.color)
        all_defensive_moves = get_available_places_by_team(enemy_king.color)
        all_defensive_moves = all_defensive_moves - enemy_king_pos
        all_attacking_moves = get_available_places_by_team(attacking_color)
        deselect_pieces
        

        all_defensive_moves.each do |coord|
            if @map[coord[0]][coord[1]] == 0
                @map[coord[0]][coord[1]] = Piece.new(:pawn,:blocker,coord)
            end
        end
        all_attacking_moves = get_available_places_by_team(attacking_color)
        if enemy_king.marked
            # This means the king is marked despite the blockers.
            return_obj[:msg] = (enemy_king.color.to_s.capitalize + " is checked! ").on_white.colorize(:red) + "\n";

            # at this point the king is marked so we need to see i/f a move can be made to kill the one that is marking the king.
            attackers = marked_by(enemy_king)
            delete_blockers
            get_all_available_places
            # i/f attacker.marked
            if attackers.all? { |a| a.marked == true }
                deselect_pieces
                get_available_places_by_team(attacking_color)
                limited_moves = enemy_king_pos.select {|p| (@map[p[0]][p[1]] == 0)|| p.class == Piece}
                attackers.each do |p|
                    attacking_attackers = marked_by(p)
                    attacking_attackers.each do |aa|
                        position = p.pos.dup
                        position[2] = [aa.pos[0],aa.pos[1]]
                        limited_moves.push(position)
                    end                
                end
                return_obj[:limited_moves] = limited_moves
                return return_obj
            else
                deselect_pieces
                get_available_places_by_team(attacking_color)
                safe_king_moves = enemy_king_pos.select {|p| (@map[p[0]][p[1]] == 0) || p.class == Piece}
                if safe_king_moves.length > 0
                    return_obj[:limited_moves] = safe_king_moves
                    return return_obj
                else
                    return_obj[:res] = true        
                end
            end
        else
            delete_blockers
            all_attacking_moves = get_available_places_by_team(attacking_color)
            directions = {
                :top => [:-,0],
                :topright => [:-,:+],
                :right => [0,:+],
                :bottomright => [:+,:+],
                :bottom => [:+,0],
                :bottomleft => [:+,:-],
                :left => [0,:-],
                :topleft => [:-,:-]
            }
            
            if enemy_king.marked
                
                # this means the king is marked but CAN be blocked
                attackers = marked_by(enemy_king)
                attack_paths = []
                kingx = enemy_king.pos[0]
                kingy = enemy_king.pos[1]

                attackers.each do |p|
                    deselect_pieces
                    attacking_cells = get_available_places(p,p.color)
                    path_cells = []
                    if p.type != :knight
                        direction = :top
                        directions.each do |d|
                            x = d[1][0]
                            y = d[1][1]
                            newx = kingx
                            newy = kingy
                            
                            if x != 0 
                                newx = kingx.send(x,1)
                            end
                            if y != 0 
                                newy = kingy.send(y,1)
                            end

                            if newx >= 0 && newx <= 7 && newy >= 0 && newy <= 7
                                if @map[newx][newy] == "mark"
                                    # now we have a direction, loop in that direction until the attacking queen is found. I/f she isn't then continue this loop
                                    correct_path = false
                                    8.times.with_index  do |i|
                                        testx = newx
                                        testy = newy
                                        if x != 0 
                                            testx = newx.send(x,i+1)
                                        end
                                        if y != 0 
                                            testy = newy.send(y,i+1)
                                        end
                                        
                                        if testx >= 0 && testx <= 7 && testy >= 0 && testy <= 7
                                            if @map[testx][testy] != 0 && @map[testx][testy] != "mark"
                                                if @map[testx][testy].type == :queen && @map[testx][testy].color == p.color
                                                    correct_path = true
                                                    break
                                                end
                                            end
                                        end
                                    end
                                    if correct_path
                                        direction = d[0]
                                        break
                                    end
                                end
                            end
                        end
                        #now we have direction, loop through everything in that direction.
                        8.times.with_index do |i|
                            startx = kingx; 
                            starty = kingy;
                            directionx = directions[direction][0];
                            directiony = directions[direction][1];

                            nextx = startx;
                            nexty = starty;
                            
                            if directionx != 0
                                nextx = startx.send(directionx,i+1) 
                                if nextx < 0 || nextx > 7
                                    nextx = startx;
                                end
                            end

                            if directiony != 0
                                nexty = starty.send(directiony,i+1) 
                                if nexty < 0 || nexty > 7
                                    nexty = starty;
                                end
                            end
                            path_cells.push([nextx,nexty]);
                            break if @map[nextx][nexty] != "mark" && @map[nextx][nexty] != 0
                        end
                        attack_paths.push(path_cells)
                    end
                end
                blockables = []
                attack_paths.each do |path|
                    #each of these are arrays of coords. The attack paths. Compare all of these with the placement of the blockers. and return the blockers that match
                    path = path.uniq
                    path.each do |coord|
                        newcoord = [coord[0],coord[1]]
                        all_defensive_moves.each do |defendingcoord|
                            newdefendingcoord = [defendingcoord[0],defendingcoord[1]]
                            if newdefendingcoord == newcoord
                                blockables.push([coord[0],coord[1],defendingcoord[2]])
                            end
                        end
                    end
                end
                safe_king_moves = enemy_king_pos.select {|p| (@map[p[0]][p[1]] == 0) || p.class == Piece}
                if safe_king_moves.length > 0
                    blockables = blockables + safe_king_moves
                end
                return_obj[:limited_moves] = blockables
            end
        end
        delete_blockers
        # return_obj[:res] = false
        return return_obj
    end

    def is_blocking?(piece)
        x = piece.pos[0]
        y = piece.pos[1]
        attacking_color = :white
        if piece.color == :white
            attacking_color = :black
        end
        king = find_piece(:king,piece.color)[0]
        all_attacking_moves = get_available_places_by_team(attacking_color)
        if !king.marked
            @map[x][y] = 0
            all_attacking_moves = get_available_places_by_team(attacking_color)
            
            if king.marked
                @map[x][y] = piece
                deselect_pieces
                return true
            end
            @map[x][y] = piece
            deselect_pieces
            return false
        end
    end

    def marked_by(marked_piece)
        attacking_color = :white
        if marked_piece.color == :white
            attacking_color = :black
        end
        all_attacking_moves = get_available_places_by_team(attacking_color)
        attackers = all_attacking_moves.select {|e| e[0] == marked_piece.pos[0] && e[1] == marked_piece.pos[1]}
        #attackers is an array like [[attacking,this,[my,pos]], [attacking,this,[my,pos]]]----<<<<<<<-----(pay close attention to the commas)
        #transforming attackers into an array of pieces.
        attacking_pieces = [];
        attackers.each do |a|
            attacking_pieces.push(@map[a[2][0]][a[2][1]])
        end
        # attackers = attackers[0][2]
        # attacker = @map[attackers[0]][attackers[1]]
        return attacking_pieces;
    
    end

    def delete_blockers
        @map.each do |row|
            row.each do |item|
                if item.class == Piece
                    if item.color == :blocker
                        @map[item.pos[0]][item.pos[1]] = 0
                    end
                end
            end
        end
    end

    def find_piece(type,color)
        pieces = []
        @map.each do |row|
            row.each do |item|
                if item.class == Piece
                    if item.type == type && item.color == color
                        pieces.push(item)
                    end
                end
            end
        end
        return pieces
        
    end

    def find_team_pieces(color)
        pieces = []
        @map.each do |row|
            row.each do |item|
                if item.class == Piece
                    if item.color == color
                        pieces.push(item)
                    end
                end
            end
        end
        return pieces
    end

end



class Piece
    attr_accessor :type, :pos, :color, :key, :marked, :selected

    def initialize(type, color, pos = [0,0])
        @type = type
        @pos = pos
        @color = color
        @marked = false
        @selected = false
        @@pieces = {
            :king => ["♔","♚"],
            :queen => ["♕","♛"],
            :rook => ["♖","♜"],
            :bishop => ["♗","♝"],
            :knight => ["♘","♞"],
            :pawn => ["♙","♟︎"],
        }
        update_key
    end

    def icon
        color = 1 #change this to 0 if you want outlined
        if @color == :black
            color = 1
        end
        return @@pieces[type][color]
    end

    def update_key
        letters = ("A".."H").to_a
        numbers = (0..7).to_a
        @key = letters[pos[0]].to_s + numbers[pos[1]].to_s
    end
end




class Player
    attr_accessor :name, :color

    def initialize(name,color)
        @name = name
        @color = color
    end

end




class Game

    def initialize(board = Board.new)
        greet
        set_players
        randomise_player
        @board = board
    end

    def output(msg) 
        puts msg
    end

    def greet
        output("Welcome to Chess game. Idk the rules. LETS PLAY")
    end

    def save
        data = {:board => @board.to_json, :currentplayer => @current_player.to_json}
        save_name = "save"+(Dir.glob('/saves/*.{txt,TXT}').length + 1).to_s+".txt"
        File.open(Dir.pwd+"/saves/"+save_name, "w"){ |myfile| myfile.puts data.to_json}
        output(`clear`)
        output("File saved as #{save_name}")
        display_board
    end
    
    def load
        # display files
        chosen_file = prompt()
    end

    def display_board
        output("Controls: \n 1 - Save and Exit\n 2 - Save and Continue\n 3 - Exit")
        @board.display
        # pieces = @board.set_default_pieces
        # pieces.each do |e|
        #     puts e.icon
        #     puts e.pos
        #     puts "\n\n"
        # end
    end 

    def set_players
        namerule = /\w/
        player1 = prompt("First player (White pieces). Choose your name",namerule)
        player2 = prompt("Second player (Black pieces). Choose your name",namerule,[player1])

        @player1 = Player.new(player1,:white)
        @player2 = Player.new(player2,:black)
    end

    def randomise_player
        # @current_player = [@player1,@player2].sample
        @current_player = @player1
    end

    def switch_players
        if @current_player == @player1
            @current_player = @player2
        else
            @current_player = @player1

        end
    end

    

    def prompt(msg,rules,blacklist=[])
        res = "";
        loop do
            output(msg)
            user_input = gets.chomp.upcase
            if user_input == "1"
                save
                exit
            elsif user_input == "2"
                save
                next
            elsif user_input == "3"
                exit
            end
            if rules.class == Array && !blacklist.include?(user_input)
                if rules.include?(user_input)
                    res = user_input
                    break
                else
                    msg = "^Please choose a valid input ^"
                    # output(`clear`)
                    print rules
                    output("\n")
                end 
            else
                if !!(user_input =~ rules) && !blacklist.include?(user_input)
                    res = user_input
                    break
                else
                    msg = "Please choose a valid input \n"
                end
            end
        end

        return res
    end

    # Game
    def start
        msg = @current_player.name + " is going first, pick your piece and make a move"
        piece_rule = /^[A-Ha-h]{1}[1-8]{1}$/
        allowed = []
        limited_moves = []
        previous_piece = ""
        loop do
            output(`clear`)
            display_board
            coords = prompt(msg,piece_rule)
            selected_piece = @board.select_piece(coords)
            # If limited moves is set it means the moves need to be limited. So remove all the others from allowed and mark THOSE as grey using a new @board function
            if selected_piece.class == Piece
                # check i\f allowed has length (i\f im killing a piece or selecting one of my own)
                if @board.is_blocking?(selected_piece)
                    allowed = ["none"]
                end
                if allowed.length > 0
                    if selected_piece.color != @current_player.color && triple_arr_include?(allowed,selected_piece.pos)
                        is_checked = move_piece(previous_piece,coords)
                        msg = is_checked[:msg] + @current_player.name + "'s turn, pick your piece and make a move."
                        allowed = []
                        limited_moves = is_checked[:limited_moves];
                    elsif allowed[0] == "none"
                        allowed = []
                        msg = "Can't move a blocking piece";
                    elsif selected_piece.color == @current_player.color 
                        msg = "Changed piece. Now move this piece or select another piece"
                        previous_piece = selected_piece;
                        allowed = @board.get_available_places(selected_piece,@current_player)
                        # allowed = allowed.each {|e| e.delete_at(2)}
                        if limited_moves.length > 0
                            # byebug
                            if selected_piece.type != :king
                                @board.deselect_pieces
                                real_allowed = []
                                limited_moves.each {|coord| real_allowed.push(coord) if allowed.include?(coord)}
                                allowed = real_allowed
                                @board.mark_pieces(allowed,selected_piece)
                            end
                        end
                    else
                        msg = "Not your piece, Try again.";
                    end
                else
                    if selected_piece.color == @current_player.color
                        msg = "Now move this piece or select another piece"
                        previous_piece = selected_piece;
                        allowed = @board.get_available_places(selected_piece,@current_player)
                        # allowed = allowed.each {|e| e.delete_at(2)}
                        if limited_moves.length > 0
                            # byebug
                            if selected_piece.type != :king
                                @board.deselect_pieces
                                real_allowed = []
                                # limited_moves.each {|coord| real_allowed.push(coord) if triple_arr_include?(allowed,coord)}
                                limited_moves.each {|coord| real_allowed.push(coord) if allowed.include?(coord)}
                                allowed = real_allowed
                                @board.mark_pieces(allowed,selected_piece)
                            end
                        end
                        
                    else
                        msg = allowed.length > 0 ? "Cannot select this piece. Try again." : "Not your piece, Try again.";
                    end
                end
                
            else
                if selected_piece == "mark"
                    is_checked = move_piece(previous_piece,coords)
                    msg = is_checked[:msg] + @current_player.name + "'s turn, pick your piece and make a move."
                    allowed = []
                    limited_moves = is_checked[:limited_moves];
                else
                    msg = "Cannot move there. Try again."
                end
            end
        end
    end

    def triple_arr_include?(haystack,needle)
        # Haystack is an array of arrays with three indeces -> [x,y,[x,y]]
        # Needle is a normal coord array -> [x,y]
        # Need to find needle in haystack minus third index in haystack
        haystack = haystack.each {|e| e.delete_at(2)}
        return haystack.include?(needle)
    end

    def move_piece(current_piece,new_coords)
        return_obj = {:msg => "", :limited_moves => []}
        @board.move_piece(current_piece.pos,new_coords)

        color = get_enemy_color(current_piece)
        enemy_king = @board.find_piece(:king,color)[0]
        checkmate_obj = @board.is_checkmate(enemy_king)
        
        if checkmate_obj[:res]
            end_game(@current_player.name + " wins! ggs")
        end
        return_obj[:limited_moves] = checkmate_obj[:limited_moves]
        # .each {|e| e.delete_at(2)}
        # byebug if return_obj[:limited_moves] != []
        switch_players
        if checkmate_obj[:msg] != "" && @current_player.color != color
            end_game(@current_player.name + " wins!! ggs")
        end
        
        @board.deselect_pieces
        return return_obj

    end

    def get_enemy_color(player_or_piece)
        color = player_or_piece.color == :white ? :black : :white;
        return color
    end

    def end_game(msg)
        output(`clear`)
        @board.deselect_pieces
        display_board
        output(msg)
        exit
    end
end


# Game.new.display_board
Game.new.start
