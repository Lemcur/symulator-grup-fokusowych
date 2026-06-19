class DeliberationWithVoteSchema < RubyLLM::Schema
  number :rating, description: "Ocena 1-5 po uwzględnieniu opinii innych uczestników grupy"
  string :pros, description: "Konkretne plusy produktu po rozważeniu opinii innych"
  string :cons, description: "Konkretne minusy/obawy po rozważeniu opinii innych"
  string :quote, description: "Charakterystyczny cytat w pierwszej osobie po deliberacji"
  boolean :revised, description: "Czy zrewidowałaś/zrewidowałeś swoją pierwotną opinię po wysłuchaniu innych? (true=zmieniam, false=zostaję przy swoim)"
  string :revision_rationale, description: "Jeśli revised=true: krótko jaki konkretny argument innego uczestnika Cię przekonał. Jeśli revised=false: pusty string."
  string :top_advantage, description: "Twój głos: JEDNA największa zaleta produktu dla CIEBIE osobiście (1 zdanie, konkretnie). Jeśli ktoś z grupy podniósł argument który Cię najbardziej przekonał - możesz powtórzyć jego myśl swoimi słowami."
  string :top_disadvantage, description: "Twój głos: JEDNA największa wada/obawa produktu dla CIEBIE osobiście (1 zdanie, konkretnie). Może powielać Twoje minusy, albo cytować argument który ktoś z grupy podniósł i Cię przekonał."
end
