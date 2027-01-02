local _,B=...
local lang=GetLocale()
local es=lang=="esES" or lang=="esMX"
local function label(en,spanish,key)
  if es then return spanish end
  return en
end
B.labels={
  bags=label("Bags","Bolsas"),bank=label("Bank","Banco"),
  equipped=label("Equipment","Equipo"),mail=label("Mail","Correo"),
  void=label("Void Storage","Vacío"),auctions=label("Auctions","Subastas"),
  currencies=label("Currencies","Monedas"),guild=label("Guild Bank","Hermandad"),
  all=label("All","Todos")
}
B.sortLabels={manual=label("Manual","Manual"),type=label("Type","Tipo"),
  quality=label("Quality","Calidad"),name=label("Name","Nombre"),
  ["item-level"]=label("Item level","Nivel")}
B.L={
  settings=label("Settings","Opciones"),search=label("Search","Buscar"),
  clear=label("Clear search","Borrar búsqueda"),close=label("Close","Cerrar"),
  location=label("Browse locations","Cambiar ubicación"),
  owner=label("Switch character","Cambiar personaje"),
  all=label("All characters","Todos los personajes"),
  guild=label("Switch guild","Cambiar hermandad"),tab=label("Tab","Pestaña"),
  view=label("View options","Opciones de vista"),groups=label("Categories","Categorías"),
  order=label("Display order","Orden visual"),mark=label("Clear new item marks","Quitar marcas de novedad"),
  sort=label("Sort and stack","Ordenar y apilar"),
  sortHelp=label("Moves items in all regular bags, including filtered items. Right-click for display order.",
    "Mueve objetos de todas las bolsas normales, incluidos los ocultos por el filtro. Clic derecho para el orden visual."),
  stop=label("Stop sorting","Detener ordenación"),
  free=label("%d/%d free","%d/%d libres"),matches=label("%d matches","%d resultados"),
  read=label("Read only","Solo lectura"),partial=label("Partial data","Datos parciales"),
  empty=label("Empty slot","Hueco libre"),slots=label("Empty slots","Huecos libres"),
  noData=label("No data yet. Visit this location to update it.","Sin datos. Visita esta ubicación para actualizarla."),
  noMatch=label("No matches","Sin resultados"),noGuild=label("No guild","Sin hermandad"),
  slot=label("Bag %d, slot %d","Bolsa %d, hueco %d"),pin=label("Alt-click to pin this slot","Alt+clic para fijar este hueco"),
  unpin=label("Alt-click to unpin this slot","Alt+clic para soltar este hueco"),
  expires=label("Expires","Caduca"),previous=label("Previous page","Página anterior"),next=label("Next page","Página siguiente"),
  sets=label("Equipment sets","Conjuntos de equipo"),
  quest=label("Quest","Misión"),junk=label("Junk","Basura"),travel=label("Travel","Viaje"),
  other=label("Other","Otros"),
  keys=label("Bag hotkeys","Atajos de bolsas"),auto=label("Enabled","Activada"),
  levels=label("Item levels","Nivel de objeto"),reverse=label("Reverse order","Orden inverso"),
  columns=label("Columns","Columnas"),scale=label("Scale","Escala"),theme=label("Theme","Tema"),
  silver=label("Classic Silver","Clásico plateado"),classic=label("Classic","Clásico"),dark=label("Dark","Oscuro"),counts=label("Tooltip counts","Recuentos"),
  profile=label("Profile","Perfil"),default=label("Default","Principal"),choose=label("Use profile","Usar perfil"),
  create=label("Save rule","Crear regla"),remove=label("Remove rule","Quitar regla"),
  rules=label("List rules in chat","Reglas en chat"),reset=label("Reset position","Restablecer posición"),
  prompt=label("Rule or profile name","Nombre de regla o perfil"),
  enter=label("Enter a name.","Escribe un nombre."),query=label("Enter a search first.","Primero escribe una búsqueda."),
  explain=label("Rules use the current search.","Las reglas usan la búsqueda actual."),
  on=label("On","Sí"),off=label("Off","No"),active=label("ready","activo"),
  waiting=label("waiting","esperando"),characters=label("characters","personajes"),
  hotkeys=label("Bag hotkeys on","Atajos activos"),original=label("Default hotkeys restored","Atajos originales"),
  toggle=label("Toggle bags","Abrir o cerrar bolsas"),
  locked=label("Some items are locked.","Hay objetos bloqueados."),
  pending=label("Sorting stopped. Item data unavailable.","Ordenación detenida. Faltan datos del objeto."),
  cancelled=label("Sorting cancelled.","Orden cancelado."),
  changed=label("Inventory changed. Check your stacks.","Cambió el inventario. Revisa las pilas."),
  capacity=label("Bag capacity changed.","Cambió la capacidad."),
  complete=label("Sorting complete.","Orden completado."),limit=label("Move limit reached.","Límite de movimientos."),
  failed=label("Could not pick up item.","No se pudo recoger el objeto."),
  cursor=label("Cursor busy. Return the item to its slot.","Cursor ocupado. Devuelve el objeto a su hueco."),
  unsafe=label("Open live bags, leave combat and clear your cursor first.","Necesitas bolsas activas, cursor libre y estar fuera de combate.")
}
function B.ProfileTitle()
  local name=JADEBAGS_548_PROFILE
  if name=="Principal" then return B.L.default end
  return name
end
local L=B.L
L.everywhere=label("Right-click to search every character.","Clic derecho para buscar en todos los personajes.")
L.boe=label("Show BoE and BoA","Mostrar BoE y BoA")
L.selected=label("Selected","Seleccionado")
L.tipLevel=label("Item level above 500","Nivel de objeto superior a 500")
L.tipGear=label("Gear level 463 or higher","Equipo de nivel 463 o más")
L.tipBind=label("Binds when equipped","Se liga al equiparlo")
L.tipAccount=label("Account bound","Ligado a la cuenta")
L.tipSoul=label("Already soulbound","Ya ligado al alma")
L.tipCombine=label("BoE above item level 450","BoE de nivel superior a 450")
L.tipSearch=label("Search item tooltips","Buscar en descripciones")
L.tipMatch=label("Press Enter to visit the next matching page.","Pulsa Intro para ir a la siguiente página con resultados.")
L.noRules=label("No custom categories yet","Aún no hay categorías propias")
L.searchRule=label("Search expression","Expresión de búsqueda")
L.back=label("Back","Volver")
L.confirm=label("Confirm","Confirmar")
L.title=label("Customise JadeBags","Personalizar JadeBags")
L.enable=label("Enable categories","Usar categorías")
L.sortButton=label("Physical sorting","Ordenación física")
L.account=label("Account","Cuenta")
L.onlyHere=label("Character","Personaje")
L.bags=label("%s's Bags","Bolsas de %s")
L.bank=label("%s's Bank","Banco de %s")
L.craft=label("Crafting","Fabricación")
L.food=label("Food","Comida")
L.potion=label("Potion","Poción")
L.hearth=label("Hearthstone","Piedra de hogar")
L.reagent=label("Reagent","Componente")
L.emptyGroup=label("Empty","Vacíos")
L.expand=label("Click to show individual slots","Clic para ver cada hueco")
L.searchHint=L.search
L.rosterHint=label("Select a character to open their bags.","Elige un personaje para ver sus bolsas.")
L.myBags=label("My bags","Mis bolsas")
L.findOwner=label("Search by character or realm","Buscar personaje o reino")
L.guildHint=label("Right-click to switch guilds.","Clic derecho para cambiar de hermandad.")
L.ownerPanel=label("All Characters","Personajes")
L.savedCharacters=label("Saved characters","Personajes guardados")
L.currentCharacter=label("Current","En uso")
L.removeInfo=label("Remove a character’s saved inventory, gold and currencies from JadeBags. Logging in again creates a new record.",
  "Borra de JadeBags el inventario, el oro y las monedas guardados. Al volver a entrar con ese personaje se crea un registro nuevo.")
L.removeAsk=label("Remove saved data for %s?","¿Borrar los datos guardados de %s?")
L.removeHint=label("This only removes the JadeBags record. Your character and shared profiles are safe.",
  "Solo se borra el registro de JadeBags. Se conservan el personaje y los perfiles compartidos.")
L.cancelRemove=label("Cancel","Cancelar")
L.deleteData=label("Delete data","Borrar datos")
L.itemLoading=label("Loading items…","Cargando objetos…")
L.trackHint=label("Shift-click to track","Mayús+clic para seguir")
L.noResult=label("No matching items","Sin coincidencias")
L.untracked=label("Other currencies","Otras monedas")
L.cap=label("You can track up to three currencies.","Puedes seguir hasta tres monedas.")
L.guide=label("Search help","Ayuda de búsqueda")
L.helpNote=label("Click an example to search.","Pulsa un ejemplo para buscar.")
L.spell=label("Name or keyword","Nombre o palabra clave")
L.access=label("Locations","Ubicaciones")
L.help=label("Search help","Ayuda de búsqueda")
L.examples=label("Click to search. Use & for AND, || for OR and ! for NOT.","Pulsa para buscar. Usa & para Y, || para O y ! para NO.")
L.bookmarks=label("Saved searches","Búsquedas guardadas")
L.favorite=label("Save current search","Guardar búsqueda actual")
L.favHint=label("Right-click a saved search to remove it.","Clic derecho para quitar una búsqueda guardada.")
L.noQuery=label("Type a search to save it.","Escribe una búsqueda para guardarla.")
L.filter=label("Click to filter by bag. Click again to clear.","Clic para filtrar por bolsa. Repite para quitar el filtro.")
L.look=label("Layout","Diseño")
L.general=label("General","General")
L.org=label("Sorting","Orden")
L.iconTab=label("Icons","Iconos")
L.services=label("Auto Open","Apertura")
L.rulesTab=L.groups
L.global=label("Search all characters","Buscar en todos los personajes")
L.bagType=label("Bag view","Vista de bolsas")
L.bankCategory=label("Bank view","Vista del banco")
L.bankColumns=label("Bank columns","Columnas del banco")
L.columns=label("Bag columns","Columnas de bolsas")
L.sizing=label("Sizing","Tamaño")
L.itemLabels=label("Icon corners","Esquinas del icono")
L.serviceBank=B.labels.bank
L.serviceMail=B.labels.mail
L.serviceMerchant=L.vendor or label("Merchant","Vendedor")
L.serviceGuild=B.labels.guild
L.serviceAuctions=B.labels.auctions
L.serviceVoid=B.labels.void
L.serviceTrade=label("Trade","Intercambio")
L.appearance=label("Appearance","Apariencia")
L.byName=label("Name","Nombre")
L.priorityDown=label("Move down","Bajar prioridad")
L.savedHint=label("Show saved searches","Mostrar búsquedas guardadas")
L.showFree=label("Show free slot count","Mostrar huecos libres")
L.showSaved=label("Saved searches button","Botón de búsquedas guardadas")
L.compact=label("Compact category labels","Títulos compactos")
L.preview=label("Preview","Vista previa")
L.moveDown=label("Move down","Bajar")
L.orderRules=label("Custom categories","Categorías propias")
L.match=label("Matching items","Objetos que coinciden")
L.editRule=label("Edit category","Editar categoría")
L.enabled=label("Enabled","Activada")

L.vendor=label("Merchant","Vendedor")
L.trade=label("Trade","Intercambio")
L.iconsTitle=label("Item information","Información de objeto")
L.windows=label("Windows","Ventanas")
L.shortcuts=label("Controls","Controles")
L.clearLocks=label("Unpin all slots","Soltar todos los huecos")
L.ignored=label("Pinned slots","Huecos fijados")
L.sortingNote=label("Alt-click to pin or unpin a slot. Right-click a pinned item in your bags to use it.","Alt+clic para fijar o soltar un hueco. Usa el objeto fijado con clic derecho.")
L.light=label("Classic","Clásico")
L.junkTint=label("Grey out junk","Atenuar basura")
L.showQuest=label("Mark quest items","Marcar objetos de misión")
L.showUpgrade=label("Pawn upgrade indicator","Mejoras de Pawn")
L.levelCorner=label("Item level position","Posición del nivel")
L.tl=label("Top left","Arriba a la izquierda")
L.tr=label("Top right","Arriba a la derecha")
L.bl=label("Bottom left","Abajo a la izquierda")
L.br=label("Bottom right","Abajo a la derecha")
L.diagonal=label("The Pawn arrow appears diagonally opposite the item level.","La flecha de Pawn ocupa la esquina diagonalmente opuesta al nivel.")
L.jade="Jade"
L.elvFallback=label("ElvUI is not loaded. Showing reference colors.","ElvUI no está cargado. Se usan colores de referencia.")
L.elvActive=label("Using your ElvUI profile colors.","Usando los colores de tu perfil de ElvUI.")
L.elvBags=label("Disable the Bags module in ElvUI to avoid opening two inventories.","Desactiva el módulo de bolsas de ElvUI para evitar que se abran dos inventarios.")
L.operators=label("Operators","Operadores")
L.keywords=label("Keywords","Palabras clave")
L.watched=label("Tracked","En seguimiento")
L.allTabs=label("All tabs","Todas las pestañas")
L.viewAll=label("All locations","Todas las ubicaciones")
L.resetLook=label("Restore appearance","Restablecer aspecto")
L.moneyLabel=label("Money","Dinero")
L.display=label("Item order","Orden de objetos")
L.sortBy=label("Sort by","Ordenar por")
L.highQuality=label("Highest quality first","Mayor calidad primero")
L.lowQuality=label("Lowest quality first","Menor calidad primero")
L.highLevel=label("Highest item level first","Mayor nivel primero")
L.lowLevel=label("Lowest item level first","Menor nivel primero")
L.byType=label("Sort and stack uses item type in Manual mode.","En modo manual, Ordenar y apilar usa el tipo de objeto.")
L.behavior=label("Actions","Acciones")
L.recent=label("Recently acquired","Objetos recientes")
L.categoriesHint=label("First matching rule wins.","Tiene prioridad la primera coincidencia.")
L.defaultCategories=label("Default categories","Categorías predeterminadas")
L.enterSearch=label("Enter a search","Escribe una búsqueda")
L.clearHint=label("Clear all new item marks","Quitar las marcas de novedad")
L.junkHelp=label("Poor quality items","Objetos de calidad pobre")
L.profiles=label("Profiles","Perfiles")
L.icons=label("Icon size","Tamaño de icono")
L.gap=label("Spacing","Espaciado")
L.alpha=label("Background opacity","Opacidad del fondo")
L.strip=label("Show equipped bags","Mostrar bolsas equipadas")
L.compress=label("Group empty slots","Agrupar huecos vacíos")
L.currencies=label("Tracked currencies","Monedas seguidas")
L.showNew=label("Glow around new items","Iluminar objetos nuevos")
L.rulesTitle=label("Custom categories","Categorías propias")
L.save=label("Save","Guardar")
L.removeShort=label("Remove","Quitar")
L.new=label("New","Nueva")
L.copy=label("Copy current profile","Copiar perfil actual")
L.rulesHelp=label("Select a rule to edit it. The first match wins.","Elige una regla para editarla. Gana la primera coincidencia.")
L.ruleName=label("Category name","Nombre de la categoría")
L.priority=label("Move up","Subir")
L.live=label("Changes apply immediately.","Los cambios se aplican al instante.")
L.profileHint=label("Each character can use a different profile.","Cada personaje puede usar un perfil distinto.")
L.copyError=label("That name is already in use.","Ya se está usando ese nombre.")
L.newName=label("New profile name","Nombre del perfil nuevo")
L.switch=label("Switch profile","Cambiar perfil")
L.current=label("Current character","Personaje actual")
L.gold=label("Gold by character","Oro por personaje")
L.total=label("Total","Total")
L.misc=label("Miscellaneous","Miscelánea")
L.quality=label("Quality borders","Bordes de calidad")
L.more=label("More","Más")
L.lock=label("Lock window position","Bloquear posición")
L.modes=label("Click for bag options. Right-click to switch views.","Clic para opciones de bolsa. Clic derecho para cambiar de vista.")
L.stacked=label("Free slots","Huecos libres")
L.clearFilters=label("Clear filters","Limpiar filtros")
L.switchView=label("Switch to %s","Cambiar a %s")
L.single=label("Single view","Vista única")
L.clearHint=label("Click to clear new item marks","Clic para quitar marcas de novedad")

L.saved=label("Saved","Guardado")
L.unsaved=label("Unsaved changes","Cambios sin guardar")
L.confirmRemoval=label("Select Confirm to remove this category.","Pulsa Confirmar para quitar la categoría.")
L.scroll=label("Scroll for more","Desplázate para ver más")
L.newRule=label("New category","Nueva categoría")
L.autoHint=label("Choose when the bags open. They close again if the addon opened them.","Elige cuándo se abren las bolsas. Se cierran solas si las abrió el addon.")

L.undoDraft=label("Revert","Revertir")
L.inactive=label("Off","Inactiva")
L.noPins=label("No pinned slots","Ningún hueco fijado")
L.nPins=label("%d slots pinned","%d huecos fijados")
L.onePin=label("One slot pinned","Un hueco fijado")
L.movingHint=label("Combines stacks and moves unpinned items in regular bags, even those dimmed by search.","Combina pilas y mueve los objetos sin fijar de las bolsas normales, incluidos los atenuados por la búsqueda.")
L.sortBankHint=label("Combines stacks and moves unpinned items in the bank, including dimmed items.","Combina pilas y mueve los objetos sin fijar del banco, incluso los atenuados.")
L.sortReadOnly=label("Switch to your bags or open your bank to sort items.","Abre tus bolsas o tu banco para ordenar objetos.")
L.openAt=label("Open bags at","Abrir las bolsas en")
L.createProfile=label("Create","Crear")
L.oneMatch=label("1 match","1 resultado")

L.shields=label("Shield","Escudo")
L.redGear=label("Tint unusable gear red","Teñir equipo no utilizable en rojo")
L.quick=label("Right-click for bag options","Clic derecho para opciones de bolsa")
L.equipBag=label("Drop a bag here to equip it.","Suelta una bolsa aquí para equiparla.")
L.changeBag=label("Click to filter. Drag a bag here to replace it.","Clic para filtrar. Arrastra otra bolsa aquí para cambiarla.")
L.bagSlot=label("Bag slot %d","Ranura de bolsa %d")
L.pawnMissing=label("Pawn is not loaded.","Pawn no está cargado.")
L.moveHint=label("Categories update immediately. In Single view, use Sort and stack to rearrange slots.","Las categorías se actualizan al instante. En vista única, usa Ordenar y apilar para cambiar los objetos de sitio.")

L.refresh=label("Refresh inventory","Actualizar inventario")
L.bagTheme=label("Bag and bank appearance","Aspecto de bolsas y banco")

L.minimap=label("Show minimap button","Botón del minimapa")
L.mapHelp=label("Left-click to toggle bags.\nRight-click for settings.","Clic izquierdo para abrir o cerrar las bolsas.\nClic derecho para opciones.")
L.mapDrag=label("Drag to move.","Arrastra para mover.")
