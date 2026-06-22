-- Library imports
local sti = require 'Libraries/sti'

-- Object imports
local Wizard = require("Objects/Wizard")
local Tree = require("Objects/Tree")
local Enemy = require("Objects/Enemy")

-- Game variables
local gameMap = nil
local backgroundColor = {0.3, 0.2, 0.1, 1}

local gameState = "menu" -- menu, playing, paused, gameover
local gameMode = "ai"    -- ai ან p2

local runner = nil        -- მოთამაშე, რომელიც გარბის
local catcher = nil       -- მეორე მოთამაშე, რომელიც იჭერს
local tree = nil
local mushroom = nil      -- AI enemy მხოლოდ AI რეჟიმში

local score = 0
local bestScore = 0
local surviveTime = 0
local lives = 3
local maxLives = 3
local damageCooldown = 0

local enemyBaseSpeed = 170
local enemySpeedStep = 35
local runnerSpeed = 300
local catcherBaseSpeed = 260
local catcherSpeedStep = 25

local fontBig = nil
local fontSmall = nil

local function resetPositions()
    runner.x = 250
    runner.y = 300

    if catcher then
        catcher.x = 650
        catcher.y = 300
    end

    if mushroom then
        mushroom.x = 800
        mushroom.y = 100
    end
end

local function resetGame(mode)
    gameMode = mode or gameMode
    gameState = "playing"

    score = 0
    surviveTime = 0
    lives = maxLives
    damageCooldown = 0

    -- Player 1: ეს არის გაქცეული მოთამაშე
    runner = Wizard:new(250, 300, {
        up = "w",
        down = "s",
        left = "a",
        right = "d"
    })
    runner:load()
    runner.speed = runnerSpeed

    tree = Tree:new(300, 400)

    if gameMode == "p2" then
        -- Player 2: ეს არის დამჭერი მოთამაშე
        catcher = Wizard:new(650, 300, {
            up = "up",
            down = "down",
            left = "left",
            right = "right"
        })
        catcher:load()
        catcher.speed = catcherBaseSpeed

        -- 2 Player რეჟიმში AI enemy აღარ გვჭირდება
        mushroom = nil
    else
        catcher = nil

        -- AI რეჟიმში მტერი მისდევს გაქცეულ მოთამაშეს
        mushroom = Enemy:new(800, 100, runner)
        mushroom:load()
        mushroom.speed = enemyBaseSpeed
    end
end

function love.load()
    gameMap = sti("Maps/grasspatch.lua")

    fontBig = love.graphics.newFont(32)
    fontSmall = love.graphics.newFont(18)
end

function love.update(dt)
    if gameState ~= "playing" then
        return
    end

    surviveTime = surviveTime + dt
    score = math.floor(surviveTime * 10)

    if damageCooldown > 0 then
        damageCooldown = damageCooldown - dt
    end

    -- ყოველ 100 ქულაზე მდევარი უფრო სწრაფდება
    local level = math.floor(score / 100)

    runner:update(dt)

    local caught = false

    if gameMode == "p2" then
        catcher.speed = catcherBaseSpeed + level * catcherSpeedStep
        catcher:update(dt)

        -- 2 Player რეჟიმში Player 2 იჭერს Player 1-ს
        caught = runner:checkRectangleCollision(catcher)
    else
        mushroom.speed = enemyBaseSpeed + level * enemySpeedStep
        mushroom:setTarget(runner)
        mushroom:update(dt)

        -- AI რეჟიმში enemy იჭერს Player 1-ს
        caught = runner:checkRectangleCollision(mushroom)
    end

    if damageCooldown <= 0 and caught then
        lives = lives - 1
        damageCooldown = 1.2

        if lives <= 0 then
            gameState = "gameover"

            if score > bestScore then
                bestScore = score
            end
        else
            resetPositions()
        end
    end
end

function love.draw()
    love.graphics.setBackgroundColor(backgroundColor)

    if gameMap then
        gameMap:draw()
    end

    if gameState == "menu" then
        drawMenu()
        return
    end

    if runner then
        runner:draw()
    end

    if catcher then
        catcher:draw()
    end

    if mushroom then
        mushroom:draw()
    end

    if tree then
        tree:draw()
    end

    drawHUD()

    if gameState == "paused" then
        drawPause()
    elseif gameState == "gameover" then
        drawGameOver()
    end
end

function drawHUD()
    love.graphics.setFont(fontSmall)
    love.graphics.setColor(1, 1, 1, 1)

    love.graphics.print("Lives: " .. lives, 20, 20)
    love.graphics.print("Score: " .. score, 20, 45)
    love.graphics.print("Best: " .. bestScore, 20, 70)

    if gameMode == "p2" then
        love.graphics.print("Mode: 2 Player", 20, 95)
        love.graphics.print("Runner: Player 1 / WASD", 20, 120)
        love.graphics.print("Catcher: Player 2 / Arrows", 20, 145)
        love.graphics.print("Catcher Speed: " .. math.floor(catcher.speed), 20, 170)
        love.graphics.print("P - Pause | ESC - Menu", 20, 195)
    else
        love.graphics.print("Mode: AI Enemy", 20, 95)
        love.graphics.print("Enemy Speed: " .. math.floor(mushroom.speed), 20, 120)
        love.graphics.print("P - Pause | ESC - Menu", 20, 145)
    end
end

function drawMenu()
    love.graphics.setColor(1, 1, 1, 1)

    love.graphics.setFont(fontBig)
    love.graphics.printf("INAKO CHASE", 0, 135, love.graphics.getWidth(), "center")

    love.graphics.setFont(fontSmall)
    love.graphics.printf("Press 1 - Play vs AI Enemy", 0, 220, love.graphics.getWidth(), "center")
    love.graphics.printf("Press 2 - Two Players", 0, 255, love.graphics.getWidth(), "center")

    love.graphics.printf("Player 1 Runner: W A S D", 0, 405, love.graphics.getWidth(), "center")
    love.graphics.printf("Player 2 Catcher: Arrow Keys", 0, 435, love.graphics.getWidth(), "center")
end

function drawPause()
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(fontBig)
    love.graphics.printf("PAUSED", 0, 250, love.graphics.getWidth(), "center")

    love.graphics.setFont(fontSmall)
    love.graphics.printf("Press P to continue", 0, 310, love.graphics.getWidth(), "center")
end

function drawGameOver()
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())

    love.graphics.setColor(1, 0.2, 0.2, 1)
    love.graphics.setFont(fontBig)

    if gameMode == "p2" then
        love.graphics.printf("PLAYER 2 CAUGHT PLAYER 1!", 0, 220, love.graphics.getWidth(), "center")
    else
        love.graphics.printf("GAME OVER", 0, 220, love.graphics.getWidth(), "center")
    end

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(fontSmall)
    love.graphics.printf("Score: " .. score, 0, 290, love.graphics.getWidth(), "center")
    love.graphics.printf("Best Score: " .. bestScore, 0, 320, love.graphics.getWidth(), "center")
    love.graphics.printf("Press R to Restart", 0, 365, love.graphics.getWidth(), "center")
    love.graphics.printf("Press ESC to Menu", 0, 395, love.graphics.getWidth(), "center")
end

function love.keypressed(key)
    if gameState == "menu" then
        if key == "1" then
            resetGame("ai")
        elseif key == "2" then
            resetGame("p2")
        end
    end

    if key == "r" and gameState == "gameover" then
        resetGame(gameMode)
    end

    if key == "p" and gameState == "playing" then
        gameState = "paused"
    elseif key == "p" and gameState == "paused" then
        gameState = "playing"
    end

    if key == "escape" then
        gameState = "menu"
    end
end
