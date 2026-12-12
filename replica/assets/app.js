// meta-onion replica client script
(function() {
    'use strict';

    console.log('meta-onion lab client loaded');

    document.addEventListener('DOMContentLoaded', function() {
        var links = document.querySelectorAll('nav a');
        links.forEach(function(link) {
            link.addEventListener('click', function(e) {
                console.log('Navigating to:', this.getAttribute('href'));
            });
        });
    });
})();