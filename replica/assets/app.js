// meta-onion hidden service node client telemetry
(function() {
    'use strict';

    var endpoints = {
        tor: '/api/directory',
        nginx: '/api/directory',
        headers: '/api/directory',
        binding: '/api/directory'
    };

    function setStatus(id, value) {
        var el = document.getElementById(id);
        if (el) el.textContent = value;
    }

    function fetchJson(path) {
        return fetch(path)
            .then(function(res) { return res.ok ? res.json() : null; })
            .catch(function() { return null; });
    }

    document.addEventListener('DOMContentLoaded', function() {
        fetchJson('/directory.json').then(function(data) {
            if (data) {
                setStatus('node-status', 'Hidden service node operational (' + data.services.length + ' services registered)');
            } else {
                setStatus('node-status', 'Directory service unreachable');
            }
        });

        fetchJson('/api/directory').then(function(info) {
            if (info && info.onion) {
                var addrEl = document.getElementById('onion-address');
                if (addrEl) addrEl.textContent = info.onion;
            }
        });

        var links = document.querySelectorAll('nav a');
        links.forEach(function(link) {
            link.addEventListener('click', function() {
                console.log('Navigating to:', this.getAttribute('href'));
            });
        });
    });
})();