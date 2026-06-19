user = User.find_or_create_by!(email: "dev@example.com") do |u|
  u.password = "password"
  u.password_confirmation = "password"
end

puts "User: #{user.email} (id=#{user.id})"

products_data = [
  {
    name: "Aplikacja do nauki języków",
    description: "Mobilna aplikacja do nauki języków obcych z elementami grywalizacji. Lekcje 5-minutowe, system streaków, rywalizacja z znajomymi."
  },
  {
    name: "MobiKod",
    description: "System płatności mobilnych zintegrowany z aplikacjami banków. Użytkownik generuje w aplikacji swojego banku 6-cyfrowy kod ważny 2 minuty. Kod wpisuje się w sklepach internetowych, terminalach POS w sklepach stacjonarnych, bankomatach lub przy przelewach na numer telefonu - płatność potwierdza się jednym tapnięciem w aplikacji banku. Bez kart fizycznych, bez NFC, bez instalacji osobnej aplikacji - rozwiązanie wbudowane w istniejące bankowości. Bezpłatne dla użytkownika. Wspierane przez konsorcjum największych polskich banków."
  },
  {
    name: "PaczkaBox",
    description: "Sieć ponad 20 000 automatycznych skrzynek do odbioru paczek 24/7, lokowanych przy osiedlach mieszkaniowych, sklepach i stacjach benzynowych. Zamówienia z e-commerce dostarczane do wybranej przez kupującego skrytki - odbiorca dostaje SMS z kodem, podchodzi o dowolnej porze i odbiera paczkę bez kontaktu z kurierem. Czas dostawy 1-2 dni, koszt zwykle 8-12 zł (taniej niż kurier do drzwi). Brak konieczności przebywania w domu w godzinach dostaw. Aplikacja mobilna pokazuje mapę najbliższych skrytek i status każdej paczki."
  },
  {
    name: "TerminPro",
    description: "Aplikacja mobilna do rezerwacji terminów u fryzjerów, kosmetyczek, manicurzystek, masażystów i innych specjalistów beauty. Wyszukiwanie po lokalizacji i typie usługi, podgląd dostępnych terminów w czasie rzeczywistym, oceny i portfolio każdego specjalisty (zdjęcia poprzednich realizacji). Płatność bezpośrednio w aplikacji lub w salonie. Automatyczne przypomnienia SMS 24h i 2h przed wizytą, opcja przełożenia jednym kliknięciem. Bezpłatna dla użytkownika - model przychodowy oparty na prowizji 3-5% pobieranej od salonu. Obecnie w aplikacji 30 000 salonów w 50 polskich miastach."
  },
  {
    name: "FreshPress",
    description: "Domowa sokowirówka połączona z WiFi, w cenie 1600 zł. Sok wytłaczany jest wyłącznie z firmowych saszetek z pokrojonymi już owocami i warzywami, dostarczanych w subskrypcji 28 zł za saszetkę (codzienna lub co drugi dzień dostawa pod drzwi). Aplikacja mobilna śledzi datę ważności każdej saszetki i blokuje wyciskanie po terminie - dla bezpieczeństwa zdrowotnego użytkownika. Pozycjonowane jako 'najzdrowszy świeżo wytłaczany sok w domu, zero pracy z pokrojeniem warzyw, zero marnowania resztek'. Saszetki dostępne w sześciu wariantach smakowych (energia, detoks, immunitet itp.)."
  },
  {
    name: "QuickStream",
    description: "Aplikacja streamingowa z serialami, filmami i programami w odcinkach trwających 7-10 minut, dedykowana wyłącznie do smartfona. Treści nie da się oglądać na telewizorze przez Chromecast/AirPlay ani na komputerze - ekskluzywne wsparcie pionowej i poziomej orientacji telefonu z innym ujęciem każdego kadru. W katalogu aktorzy hollywoodzcy (premium produkcje), nowe odcinki codziennie. Dwa plany abonamentu: 24 zł/mies. z reklamami przed odcinkiem, 35 zł/mies. bez reklam. Koncept: dostarczanie 'wciągającego krótkiego contentu' w drodze do pracy, w kolejce, w czasie przerwy."
  },
  {
    name: "SmartLens",
    description: "Okulary z wbudowanym miniaturowym ekranem (widocznym tylko dla noszącego) oraz przednią kamerą HD. Sterowanie głosowe ('OK okulary...') i ruchami głowy. Wyświetlają powiadomienia z telefonu, nawigację GPS strzałkami w polu widzenia, robią zdjęcia i nagrywają wideo z perspektywy oczu jednym poleceniem. Cena 6000 zł. Bateria na 6-8 godzin użytkowania, ładowanie przez USB-C. Pozycjonowane jako 'następny krok po smartfonie' - osobisty komputer noszony stale, eliminujący konieczność wyjmowania telefonu z kieszeni. Dostępne w trzech wariantach oprawek (klasyczne, sportowe, korekcyjne)."
  }
]

products_data.each do |attrs|
  product = user.products.find_or_create_by!(name: attrs[:name]) do |p|
    p.description = attrs[:description]
  end
  puts "Product: #{product.name} (id=#{product.id})"
end

focus_group = user.focus_groups.find_or_create_by!(name: "Pilot - kobiety 25-34, miasta") do |fg|
  fg.product = user.products.find_by!(name: "Aplikacja do nauki języków")
  fg.sample_size = 12
  fg.generation_mode = :proportions
  fg.status = :pending
  fg.target_demographics = {
    "wiek" => { "25-29" => 0.5, "30-34" => 0.5 },
    "plec" => { "kobieta" => 1.0 },
    "miejsce_zamieszkania" => { "duze_miasto" => 0.6, "srednie_miasto" => 0.4 }
  }
end

if focus_group.previously_new_record?
  GeneratePersonasJob.perform_later(focus_group.id)
  puts "FocusGroup: #{focus_group.name} (id=#{focus_group.id}, status=#{focus_group.status}) - enqueued GeneratePersonasJob"
else
  puts "FocusGroup: #{focus_group.name} (id=#{focus_group.id}, status=#{focus_group.status}) - already exists, no job enqueued"
end
