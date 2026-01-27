module namespace facets-config="http://teipublisher.com/api/facets-config";

import module namespace config="http://www.tei-c.org/tei-simple/config" at "config.xqm";

declare namespace tei="http://www.tei-c.org/ns/1.0";

declare function facets-config:get-name($id as xs:string, $type as xs:string) as xs:string {
    let $entity := collection($config:register-root)/id($id)
    return head((
            switch ($type)
                case 'place' return head(($entity//tei:placeName[@type = "main"], $entity//tei:placeName))
                case 'actor' return head(($entity//(tei:persName | tei:orgName)[@type = "main"], $entity//tei:placeName))
                default return "ERR",
             "Unresolvable entity " || $id || " of type " || $type)
        )
};

(:
 : Display configuration for facets to be shown in the sidebar. The facets themselves
 : are configured in the index configuration, collection.xconf.
 :)
declare variable $facets-config:facets := [
   map {
  "dimension": "place",
  "heading": "Entstehungsort",
  "max": 100,
  "hierarchical": false(),
  "output": function($label) {
    let $doc := doc("/db/apps/wvh/data/registers/places.xml")
    let $entry := $doc//tei:place[@xml:id = $label]
    let $name := normalize-space($entry/tei:placeName[@type='main'][1])
    return if ($name) then $name else $label
  }
},


    map {
  "dimension": "genre",
  "heading": "Gattung",
  "max": 10,
  "hierarchical": true()
},

    map {
        "dimension": "language",
        "heading": "Sprache",
        "max": 7,
        "hierarchical": false(),
        "output": function($label) {
            switch($label)
                case "de" return "Deutsch"
                case "es" return "Spanisch"
                case "la" return "Latein"
                case "fr" return "Französisch"
                case "en" return "Englisch"
                case "grc" return "Altgriechisch"
                case "it" return "Italienisch"
                default return $label
        }
    },
    map {
    "dimension": "keywords",
    "heading": "Thema",
    "max": 50,
    "hierarchical": false()
}
];