% Mazo propio original para Proyecto 2 - Mundo Chiquito

% --- Catálogo: Mostros ---
mostro(dragon_ignis,      8, fuego,     3000).
mostro(salamandra_solar,  4, fuego,     1500).
mostro(fenix_ceniza,      8, viento,    2400).
mostro(espectro_abismal,  4, oscuridad, 1800).
mostro(caballero_alba,    6, luz,       2400).
mostro(golem_basalto,     6, tierra,    2200).

% --- Catálogo: Conjuros ---
conjuro(mundo_chiquito).
conjuro(tormenta_arcana).

% --- Cartas en el mazo (1 a 3 copias) ---
en_mazo(dragon_ignis,     2).
en_mazo(salamandra_solar, 3).
en_mazo(fenix_ceniza,     2).
en_mazo(espectro_abismal, 2).
en_mazo(caballero_alba,   2).
en_mazo(golem_basalto,    1).
en_mazo(mundo_chiquito,   3).
en_mazo(tormenta_arcana,  1).

% --- Cartas en la mano (solo mostros) ---
en_mano(dragon_ignis).
en_mano(salamandra_solar).
en_mano(caballero_alba).