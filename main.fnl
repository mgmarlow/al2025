; Bootstrapped from:
; https://sr.ht/~benthor/absolutely-minimal-love2d-fennel/

(local gamestate (require :lib.gamestate))
(local play (require "states/play.fnl"))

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
