.abi "/usr/local/share/vitelle/vitelle.sym"
  target: "VT"
.code
  jmp &main
  body:
    psh 0
    vrm #0
    loop.begin:
      vrg #0
      psh 10
      sys real.lt #2
      brf &loop.end
      pop
      vrg #0
      psh "\n"
      sys console.print #2
      pop
      vrg #0
      psh 1
      sys real.add #2
      vrs #0
      jmp &loop.begin
    loop.end:
    pop
    hlt #0
  main:
    jmp &body
