// pEsperaSegundos -- pausa entre uma cidade e outra na chamada da Open-Meteo.
// Motivo: o plano gratuito conta 1 chamada a cada 2 semanas de dados por local. 731 dias = ~52 chamadas por cidade.
// Limites: 600/min, 5.000/hora, 10.000/dia. Com 40 s de pausa: ~78 chamadas/min e ~4.700/hora (dentro do limite).
40 meta [IsParameterQuery = true, Type = "Number", IsParameterQueryRequired = true]
