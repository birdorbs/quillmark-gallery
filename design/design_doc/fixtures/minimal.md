~~~
$quill: design_doc@0.1
$kind: main
title: Cache route shapes on the console
authors:
  - name: Tomás Okafor
status: draft
goals:
  - The map draws in under a second with no network.
~~~

The console downloads every route shape each time it starts, about 4 MB over a mobile connection. We will store the shapes on the device and ask only for those whose version has changed.

The version is a hash in the route list, which the console already fetches. A shape that fails its hash is thrown away and downloaded again.
