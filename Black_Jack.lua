-- Global varibles because when they were intialized inside the loop they would reset and not store any state.

playerPoints = 1000
dealerPoints = 1000
increment = 150
round = 1

function love.load()
    love.graphics.setBackgroundColor(1, 1, 1)

    images = {}
    for nameIndex, name in ipairs({
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13,
        'pip_heart', 'pip_diamond', 'pip_club', 'pip_spade',
        'mini_heart', 'mini_diamond', 'mini_club', 'mini_spade',
        'card', 'card_face_down',
        'face_jack', 'face_queen', 'face_king',
    }) do
        images[name] = love.graphics.newImage('images/'..name..'.png')
    end

    function takeCard(hand)
        table.insert(hand, table.remove(deck, love.math.random(#deck)))
    end
    --tracks the total value of the cards for each player
    function getTotal(hand)
        local total = 0
        local hasAce = false

        for cardIndex, card in ipairs(hand) do
            if card.rank > 10 then
                total = total + 10
            else
                total = total + card.rank
            end

            if card.rank == 1 then
                hasAce = true
            end
        end

        if hasAce and total <= 11 then
            total = total + 10
        end

        return total
    end
    -- Adds points to the player or dealer total if they win
    function addPoints(points)
        return points + increment

    end    
    -- Subtracts points of the dealer or player if they lose
    function subPoints(points)
        return points - increment
        
    end    
    --  Tracks the number of rounds, and when the player wins or loses the round, the counter goes up
    function nextRound(round)
        return round + 1
        
    end
    -- Bet amount of points that player wants to lose/gain
    function Bet()
        
    end

    local buttonY = 230
    local buttonHeight = 25
    local textOffsetY = 6
--Button creation for all the buttons. Includes the dimentions and the text written in them. 
    buttonHit = {
        x = 10,
        y = buttonY,
        width = 53,
        height = buttonHeight,
        text = 'Hit!',
        textOffsetX = 16,
        textOffsetY = textOffsetY,
    }

    buttonStand = {
        x = 70,
        y = buttonY,
        width = 53,
        height = buttonHeight,
        text = 'Stand',
        textOffsetX = 8,
        textOffsetY = textOffsetY,
    }

    buttonPlayAgain = {
        x = 10,
        y = buttonY,
        width = 113,
        height = buttonHeight,
        text = 'Play again',
        textOffsetX = 24,
        textOffsetY = textOffsetY,
    }

    buttonDoubleDown = {
        x = 130,
        y = buttonY,
        width = 96,
        height = buttonHeight,
        text = 'Double Down',
        textOffsetX = 8,
        textOffsetY = textOffsetY,
    }

    function isMouseInButton(button)
        return love.mouse.getX() >= button.x
        and love.mouse.getX() < button.x + button.width
        and love.mouse.getY() >= button.y
        and love.mouse.getY() < button.y + button.height
    end

    function reset()
        deck = {}
        for suitIndex, suit in ipairs({'club', 'diamond', 'heart', 'spade'}) do
            for rank = 1, 13 do
                table.insert(deck, {suit = suit, rank = rank})
            end
        end

        playerHand = {}
        takeCard(playerHand)
        takeCard(playerHand)

        dealerHand = {}
        takeCard(dealerHand)
        takeCard(dealerHand)

        roundOver = false
    end

    reset()
end

function love.mousereleased()
    if not roundOver then
        -- This is the call back function for the hit button. 
        -- The hit button allows for the player to take cards.
        -- The hit button also allows for the player to gain or lose 150 points based on if they win or lose that round.
        -- The round is lost if you hit and go over 21.
        if isMouseInButton(buttonHit) then
            increment = 150
            takeCard(playerHand)
            if getTotal(playerHand) >= 21 then
                roundOver = true
            end
        -- If the player hits stand the round ends and the the points for
        -- either the dealer or player increments up by 150
        elseif isMouseInButton(buttonStand) then
            increment = 150
            roundOver = true

        elseif isMouseInButton(buttonDoubleDown) then
            increment = increment + 300
            roundOver = true
            
        end

        if roundOver then
            while getTotal(dealerHand) < 17 do
                takeCard(dealerHand)
            end

            if getTotal(playerHand) > 21 then
                playerPoints = subPoints(playerPoints)
                dealerPoints = addPoints(dealerPoints)
                round = nextRound(round)
                --roundOver = true
            elseif (getTotal(playerHand) == 21 and (getTotal(playerHand) ~= getTotal(dealerHand))) then
                playerPoints = addPoints(playerPoints)
                dealerPoints = subPoints(dealerPoints)
                round = nextRound(round)
                --roundOver = true
            elseif (getTotal(dealerHand) > 21) then
                playerPoints = addPoints(playerPoints)
                dealerPoints = subPoints(dealerPoints)
                round = nextRound(round)
            elseif ((getTotal(playerHand) == getTotal(dealerHand))
             or (getTotal(playerHand) > 21 and getTotal(dealerHand) > 21))
            then
                round = nextRound(round)
            elseif ((getTotal(playerHand) < 21 and getTotal(dealerHand) < 21)
             and ((21 - getTotal(playerHand)) < (21 - getTotal(dealerHand))))
            then
                playerPoints = addPoints(playerPoints)
                dealerPoints = subPoints(dealerPoints)
                round = nextRound(round)
            elseif ((getTotal(playerHand) < 21 and getTotal(dealerHand) < 21)
             and ((21 - getTotal(playerHand)) > (21 - getTotal(dealerHand))))
            then
                playerPoints = subPoints(playerPoints)
                dealerPoints = addPoints(dealerPoints)
                round = nextRound(round)
            end
        end
    elseif isMouseInButton(buttonPlayAgain) then
        reset()
    end
end
    -- This love.draw function allows for proper orentation of the cards on the screen.
    -- Also depending on the rank of the card this function will draw from the image folder that coresponds to that card.    
function love.draw()
    local function drawCard(card, x, y)
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(images.card, x, y)

        if card.suit == 'heart' or card.suit == 'diamond' then
            love.graphics.setColor(.89, .06, .39)
        else
            love.graphics.setColor(.2, .2, .2)
        end

        local cardWidth = 53
        local cardHeight = 73

        local function drawCorner(image, offsetX, offsetY)
            love.graphics.draw(
                image,
                x + offsetX,
                y + offsetY
            )
            love.graphics.draw(
                image,
                x + cardWidth - offsetX,
                y + cardHeight - offsetY,
                0,
                -1
            )
        end

        drawCorner(images[card.rank], 3, 4)
        drawCorner(images['mini_'..card.suit], 3, 14)

        if card.rank > 10 then
            local faceImage
            -- King queen and jack are represented by seperate numbers and call for specfic images based on that number
            if card.rank == 11 then
                faceImage = images.face_jack
            elseif card.rank == 12 then
                faceImage = images.face_queen
            elseif card.rank == 13 then
                faceImage = images.face_king
            end

            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(faceImage, x + 12, y + 11)
        else
            local function drawPip(offsetX, offsetY, mirrorX, mirrorY)
                local pipImage = images['pip_'..card.suit]
                local pipWidth = 11

                love.graphics.draw(
                    pipImage,
                    x + offsetX,
                    y + offsetY
                )
                if mirrorX then
                    love.graphics.draw(
                        pipImage,
                        x + cardWidth - offsetX - pipWidth,
                        y + offsetY
                    )
                end
                if mirrorY then
                    love.graphics.draw(
                        pipImage,
                        x + offsetX + pipWidth,
                        y + cardHeight - offsetY,
                        0,
                        -1
                    )
                end
                if mirrorX and mirrorY then
                    love.graphics.draw(
                        pipImage,
                        x + cardWidth - offsetX,
                        y + cardHeight - offsetY,
                        0,
                        -1
                    )
                end
            end

            local xLeft = 11
            local xMid = 21
            local yTop = 7
            local yThird = 19
            local yQtr = 23
            local yMid = 31

            if card.rank == 1 then
                drawPip(xMid, yMid)

            elseif card.rank == 2 then
                drawPip(xMid, yTop, false, true)

            elseif card.rank == 3 then
                drawPip(xMid, yTop, false, true)
                drawPip(xMid, yMid)

            elseif card.rank == 4 then
                drawPip(xLeft, yTop, true, true)

            elseif card.rank == 5 then
                drawPip(xLeft, yTop, true, true)
                drawPip(xMid, yMid)

            elseif card.rank == 6 then
                drawPip(xLeft, yTop, true, true)
                drawPip(xLeft, yMid, true)

            elseif card.rank == 7 then
                drawPip(xLeft, yTop, true, true)
                drawPip(xLeft, yMid, true)
                drawPip(xMid, yThird)

            elseif card.rank == 8 then
                drawPip(xLeft, yTop, true, true)
                drawPip(xLeft, yMid, true)
                drawPip(xMid, yThird, false, true)

            elseif card.rank == 9 then
                drawPip(xLeft, yTop, true, true)
                drawPip(xLeft, yQtr, true, true)
                drawPip(xMid, yMid)

            elseif card.rank == 10 then
                drawPip(xLeft, yTop, true, true)
                drawPip(xLeft, yQtr, true, true)
                drawPip(xMid, 16, false, true)
            end
        end
    end

    local cardSpacing = 60
    local marginX = 10
  

    if playerPoints == 0 then 
        playerPoints = 1000
        dealerPoints = 1000
        round = 1 
    end    

    for cardIndex, card in ipairs(dealerHand) do
        local dealerMarginY = 30
        if not roundOver and cardIndex == 1 then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(images.card_face_down, marginX, dealerMarginY)
        else
            drawCard(card, ((cardIndex - 1) * cardSpacing) + marginX, dealerMarginY)
        end
    end

    for cardIndex, card in ipairs(playerHand) do
        drawCard(card, ((cardIndex - 1) * cardSpacing) + marginX, 140)
    end

    love.graphics.setColor(0, 0, 0)

    if roundOver then
        --Tracks the totals of both hands and checks if the hand of both the dealer and the player and checks to see which has the hand that is closer to or over 21.
        local function hasHandWon(thisHand, otherHand)
            return getTotal(thisHand) <= 21
            and (
                getTotal(otherHand) > 21
                or getTotal(thisHand) > getTotal(otherHand)
            )
        end

        local function drawWinner(message)
            love.graphics.print(message, marginX, 268)
        end

        if hasHandWon(playerHand, dealerHand) then
        
            drawWinner('Player wins') 
        elseif hasHandWon(dealerHand, playerHand) then
            
            drawWinner('Dealer wins')
        else
            drawWinner('Draw')
        end
    end

    if roundOver then
        love.graphics.print('Total: '..getTotal(dealerHand), marginX, 10)
        
        
    else
        love.graphics.print('Total: ?', marginX, 10)
    end
    --print statements for the buttons and the positions of each button 
    love.graphics.print('Round: '..round, 275, 10)
    love.graphics.print('Total: '..getTotal(playerHand), marginX, 120)
    love.graphics.print('Player Points: '..playerPoints, 100, 120)
    love.graphics.print('Dealer Points: '..dealerPoints, 100, 10)

    
    --The buttons colors/shapes
    local function drawButton(button)
        if isMouseInButton(button) then
            love.graphics.setColor(1, .8, .3)
        else
            love.graphics.setColor(1, .5, .2)
        end

        love.graphics.rectangle('fill', button.x, button.y, button.width, button.height)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(button.text, button.x + button.textOffsetX, button.y + button.textOffsetY)
    end
    -- The if else statement allows for the buttons to show up. If the round ends Play again shows up
    -- If the round does not end then the hit, stand and double down still function
    if roundOver then
        drawButton(buttonPlayAgain)
    else
        drawButton(buttonHit)
        drawButton(buttonStand)
        drawButton(buttonDoubleDown)
    end
end
