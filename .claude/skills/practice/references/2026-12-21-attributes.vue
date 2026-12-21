<!--
drill: html/vue attribute text objects + add-attribute
subject: ra (inner attr value) / ta (around attr name+value) / <C-j> (add attr)
augment: ra=inner, ta=around on the HAEI layout. ra selects only the quoted
  value; ta selects the whole name="value". <C-j> breaks the line at the cursor
  into an indented new line in insert mode (for a fresh attribute).

- [ ] TODO: cursor on class value, cra, type new value -> (should replace only the value, keep class=)
- [ ] TODO: cursor on :size attr, dta -> (should delete the whole attribute)
- [ ] TODO: cursor on @click attr, yta then p elsewhere -> (should yank the whole attribute)
- [ ] TODO: cursor after the tag name, <C-j>, type an attribute -> (should add it on an indented new line)
- [ ] TODO: cursor on id value, vra then s' -> (should visually select the value and surround it)
-->
<template>
  <!-- Section 1: cra = change inner attribute value -->
  <v-icon class="mdi-home" :size="24" @click="onClick" id="main">
    hello
  </v-icon>



  <!-- Section 2: dta = delete around attribute -->
  <v-btn color="primary" variant="flat" :disabled="loading" >
    Save
  </v-btn>



  <!-- Section 3: yta = yank around attribute, p to paste -->
  <input type="text" placeholder="name" required />



  <!-- Section 4: <C-j> = add a new attribute line -->
  <v-card elevation="2">
    body
  </v-card>
</template>
