const React = window.SP_REACT;

function suppress() {
  const store = window.SystemPowerStore;
  if (store && !store.m_bShowingConnectedSlowDetails) {
    store.m_bShowingConnectedSlowDetails = true;
  }
}

export default function () {
  suppress();
  const timer = setInterval(suppress, 5000);

  return {
    name: "Hide Slow Charger",
    title: React.createElement("div", null, "Hide Slow Charger"),
    content: React.createElement(
      "div",
      { style: { padding: "0 16px" } },
      "Steam's Slow Charger dialog is turned off.",
    ),
    icon: React.createElement("span", null, "⚡"),
    onDismount() {
      clearInterval(timer);
      const store = window.SystemPowerStore;
      if (store) {
        store.m_bShowingConnectedSlowDetails = false;
      }
    },
  };
}
