xquery version "3.1";

module namespace timeline="http://teipublisher.com/api/timeline";

declare namespace tei="http://www.tei-c.org/ns/1.0";

import module namespace config="http://www.tei-c.org/tei-simple/config" at "config.xqm";

declare function timeline:timeline($request as map(*)) {
  let $entries := session:get-attribute($config:session-prefix || '.hits')

  let $datedEntries :=
    for $entry in $entries
    let $doc := doc(base-uri($entry))
    let $dateEl := $doc//tei:profileDesc/tei:creation/tei:date
    let $date :=
      try {
        timeline:get-date($dateEl)
      } catch * {
        ()
      }
    where exists($date)
          and year-from-date($date) ne 1000
    return
      map {
        "date": $date
      }

  return
    map:merge(
      for $d in distinct-values(for $e in $datedEntries return $e("date"))
      let $docs := for $e in $datedEntries where $e("date") = $d return $e
      order by $d
      return
        map:entry(
          format-date($d, "[Y0001]-[M01]-[D01]"),
          map {
            "count": count($docs),
            "info": ''
          }
        )
    )
};




declare function timeline:get-date($date)  {
    if($date/@when)
        then xs:date(timeline:normalize-date($date/@when/string()))
    else if($date/@notBefore)
        then xs:date(timeline:normalize-date($date/@notBefore/string()))
    else if($date/@notAfter)
        then xs:date(timeline:normalize-date($date/@notAfter/string()))
    else (
    )
};

declare function timeline:normalize-date($date as xs:string) {
    if (matches($date, "^\d{4}-\d{2}$")) then
        $date || "-01"
    else if (matches($date, "^\d{4}$")) then
        $date || "-01-01"
    else
        $date
};

