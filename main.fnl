; Bootstrapped from:
; https://sr.ht/~benthor/absolutely-minimal-love2d-fennel/

(local gamestate (require :lib.gamestate))
(local Camera (require :lib.camera))

(local play {})

(fn play.enter []
  (set play.ship {:x 400
                  :y 300
                  :rotation 0
                  :velocity 0
                  :velocityLevel 1
                  :velocityLevels [0 50 100 200]
                  :acceleration 50
                  :rotationSpeed 1.5
                  :image (love.graphics.newImage "assets/ship_player.png")})
  (set play.camera (Camera play.ship.x play.ship.y)))

(fn play.update [self dt]
  (let [ship play.ship
        target-velocity (. ship.velocityLevels ship.velocityLevel)]
    (when (< ship.velocity target-velocity)
      (set ship.velocity (math.min target-velocity (+ ship.velocity (* ship.acceleration dt)))))
    (when (> ship.velocity target-velocity)
      (set ship.velocity (math.max target-velocity (- ship.velocity (* ship.acceleration dt)))))

    (when (> ship.velocity 0)
      (let [rotation-modifier (math.max 0.4 (math.min 1.2 (/ 100 ship.velocity)))]
        (when (love.keyboard.isDown "a")
          (set ship.rotation (- ship.rotation (* ship.rotationSpeed rotation-modifier dt))))
        (when (love.keyboard.isDown "d")
          (set ship.rotation (+ ship.rotation (* ship.rotationSpeed rotation-modifier dt)))))

      (set ship.x (+ ship.x (* ship.velocity (math.cos ship.rotation) dt)))
      (set ship.y (+ ship.y (* ship.velocity (math.sin ship.rotation) dt)))))

  (play.camera:lookAt play.ship.x play.ship.y))

(fn play.draw []
  (play.camera:attach)
  (let [ship play.ship
        ox (/ (ship.image:getWidth) 2)
        oy (/ (ship.image:getHeight) 2)
        visual-rotation (- ship.rotation (/ math.pi 2))]
    (love.graphics.draw ship.image ship.x ship.y visual-rotation 1 1 ox oy))
  (play.camera:detach)
  (let [screen-height (love.graphics.getHeight)
        velocity-text (string.format "Velocity: %.0f (Level %d)" play.ship.velocity play.ship.velocityLevel)]
    (love.graphics.print velocity-text 10 (- screen-height 30))))

(fn play.keypressed [self key]
  (when (= key "escape")
    (love.event.quit))
  (when (= key "w")
    (let [ship play.ship]
      (when (< ship.velocityLevel 4)
        (set ship.velocityLevel (+ ship.velocityLevel 1)))))
  (when (= key "s")
    (let [ship play.ship]
      (when (> ship.velocityLevel 1)
        (set ship.velocityLevel (- ship.velocityLevel 1))))))

(fn love.load []
  ;; Bootstrapping code from starter template
  (: (love.thread.newThread "require('love.event')
while 1 do love.event.push('stdin', io.read('*line')) end") :start)
  (love.window.setTitle "al2025")
  (gamestate.registerEvents)
  (gamestate.switch play))

;; Bootstrapping code from starter template
(fn love.handlers.stdin [line]
  (let [(ok val) (pcall fennel.eval line)]
    (print (if ok (fennel.view val) val))))
