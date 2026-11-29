function copyCode(button) {
  const codeElement = button.parentElement.querySelector('code');
  navigator.clipboard.writeText(codeElement.innerText).then(() => {
    const originalText = button.innerText;
    button.innerText = 'Copiado!';
    setTimeout(() => {
      button.innerText = originalText;
    }, 1800);
  });
}

function pauseOtherVideos(activeVideo) {
  document.querySelectorAll('video').forEach((video) => {
    if (video !== activeVideo && !video.paused) {
      video.pause();
    }
  });
}

document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('video').forEach((video) => {
    video.addEventListener('play', () => pauseOtherVideos(video));
  });
});

function openTab(event, tabId) {
  const panels = document.querySelectorAll('.tab-panel');
  const buttons = document.querySelectorAll('.tab-btn');

  panels.forEach((panel) => {
    if (panel.id !== tabId) {
      panel.querySelectorAll('video').forEach((video) => {
        if (!video.paused) video.pause();
      });
    }
    panel.classList.remove('active');
  });

  buttons.forEach((btn) => {
    btn.classList.remove('active');
  });

  document.getElementById(tabId).classList.add('active');
  event.currentTarget.classList.add('active');
}