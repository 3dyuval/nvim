;; extends

; Tags
(element) @tag.outer
(start_tag) @tag.inner
(self_closing_tag) @tag.outer
(self_closing_tag) @jsx_self_closing_element

; Template element
(template_element) @tag.outer

; Attributes (plain + v-bind/v-for/@event directives)
[
  (attribute)
  (directive_attribute)
] @attribute.outer

(attribute_value) @attribute.inner
