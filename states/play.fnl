(local Camera (require :lib.camera))

(local play {})

(local map (require :maps.map))

(local world-bounds {:width (* map.width map.tilewidth)
                     :height (* map.height map.tileheight)})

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
  (set play.camera (Camera play.ship.x play.ship.y))

  ;; Load tileset
  (let [tileset (. map.tilesets 1)]
    (set play.tileset-image (love.graphics.newImage (.. "maps/" tileset.image)))
    (set play.tile-quads [])

    ;; Create quads for each tile
    (for [i 1 tileset.tilecount]
      (let [tile-id (- i 1)
            tile-x (* (% tile-id tileset.columns) tileset.tilewidth)
            tile-y (* (math.floor (/ tile-id tileset.columns)) tileset.tileheight)
            quad (love.graphics.newQuad tile-x tile-y
                                         tileset.tilewidth tileset.tileheight
                                         tileset.imagewidth tileset.imageheight)]
        (tset play.tile-quads i quad)))))

(fn play.update [self dt]
  (let [ship play.ship
        target-velocity (. ship.velocityLevels ship.velocityLevel)]
    (when (< ship.velocity target-velocity)
      (set ship.velocity (math.min target-velocity (+ ship.velocity (* ship.acceleration dt)))))
    (when (> ship.velocity target-velocity)
      (set ship.velocity (math.max target-velocity (- ship.velocity (* ship.acceleration dt)))))

    (let [rotation-modifier (if (= ship.velocity 0)
                                0.4
                                (math.max 0.4 (math.min 1.2 (/ 100 ship.velocity))))]
      (when (love.keyboard.isDown "a")
        (set ship.rotation (- ship.rotation (* ship.rotationSpeed rotation-modifier dt))))
      (when (love.keyboard.isDown "d")
        (set ship.rotation (+ ship.rotation (* ship.rotationSpeed rotation-modifier dt)))))

    (when (> ship.velocity 0)
      (set ship.x (+ ship.x (* ship.velocity (math.cos ship.rotation) dt)))
      (set ship.y (+ ship.y (* ship.velocity (math.sin ship.rotation) dt)))

      (set ship.x (math.max 0 (math.min world-bounds.width ship.x)))
      (set ship.y (math.max 0 (math.min world-bounds.height ship.y)))))

  (let [screen-width (love.graphics.getWidth)
        screen-height (love.graphics.getHeight)
        half-width (/ screen-width 2)
        half-height (/ screen-height 2)
        cam-x (math.floor (math.max half-width (math.min (- world-bounds.width half-width) play.ship.x)))
        cam-y (math.floor (math.max half-height (math.min (- world-bounds.height half-height) play.ship.y)))]
    (play.camera:lookAt cam-x cam-y)))

(fn play.draw []
  (play.camera:attach)

  ;; Draw tile layers
  (each [_ layer (ipairs map.layers)]
    (when (= layer.type "tilelayer")
      (for [y 1 layer.height]
        (for [x 1 layer.width]
          (let [tile-index (+ (* (- y 1) layer.width) x)
                gid (. layer.data tile-index)]
            (when (> gid 0)
              (let [quad (. play.tile-quads gid)
                    draw-x (* (- x 1) map.tilewidth)
                    draw-y (* (- y 1) map.tileheight)]
                (love.graphics.draw play.tileset-image quad draw-x draw-y))))))))

  ;; Draw ship
  (let [ship play.ship
        ox (/ (ship.image:getWidth) 2)
        oy (/ (ship.image:getHeight) 2)
        visual-rotation (- ship.rotation (/ math.pi 2))]
    (love.graphics.draw ship.image ship.x ship.y visual-rotation 0.5 0.5 ox oy))
  (play.camera:detach)

  ;; Draw UI
  (let [screen-height (love.graphics.getHeight)
        directions ["E" "SE" "S" "SW" "W" "NW" "N" "NE"]
        normalized-rotation (% (+ play.ship.rotation (* 2 math.pi)) (* 2 math.pi))
        direction-index (+ 1 (math.floor (/ (+ normalized-rotation (/ math.pi 8)) (/ math.pi 4))))
        direction (. directions (+ 1 (% (- direction-index 1) 8)))
        velocity-text (string.format "Velocity: %.0f (Level %d) %s" play.ship.velocity play.ship.velocityLevel direction)]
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

play
