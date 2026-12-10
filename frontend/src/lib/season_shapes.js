export const palettes = {
  flowers: [["#f8b6d2", "#d85d95"], ["#ffe6a8", "#cfa63b"], ["#d7c2ff", "#7b5fbf"], ["#c9f2c7", "#4c9654"]],
  snow:    [["#dcebf8", "#5b8fc4"], ["#e8f2fb", "#6f9fcf"]],
  leaves:  [["#f4a259", "#a8551f"], ["#e76f51", "#9c3b22"], ["#e9c46a", "#a0802a"], ["#c9773b", "#7a4318"]],
  hearts:  [["#ff8fab", "#c9184a"], ["#ffb3c6", "#d6336c"], ["#ff4d6d", "#a4133c"]],
  rain:    [["#8fb8d8", "#4a7c9b"], ["#a9c8e2", "#5b8fc4"]],
};

export const shapes = {
  flowers(svg, rc, [fill, stroke]) {
    const petals = [[50,25],[75,50],[50,75],[25,50],[33,33],[67,33],[67,67],[33,67]];
    for (const [x, y] of petals) {
      svg.appendChild(rc.ellipse(x, y, 22, 22, { fill, stroke, fillStyle: "solid", roughness: 2, strokeWidth: 1.8 }));
    }
    svg.appendChild(rc.circle(50, 50, 18, { fill: "#ffe36e", stroke: "#9c7c00", fillStyle: "solid", roughness: 1.5 }));
  },
  snow(svg, rc, [fill, stroke]) {
    const o = { fill, stroke, fillStyle: "solid", strokeWidth: 2, roughness: 2 };

    for (let k = 0; k < 6; k++) {
      const turn = `rotate(${k * 60} 50 50)`;
      const arm = rc.ellipse(50, 30, 12, 38, o);
      const tip = rc.circle(50, 10, 13, o);
      arm.setAttribute("transform", turn);
      tip.setAttribute("transform", turn);
      svg.appendChild(arm);
      svg.appendChild(tip);
    }

    svg.appendChild(rc.circle(50, 50, 22, o));
  },
  leaves(svg, rc, [fill, stroke]) {
    svg.appendChild(rc.path("M50 8 Q88 40 50 92 Q12 40 50 8 Z", { fill, stroke, fillStyle: "solid", strokeWidth: 2.5, roughness: 1.5 }));
    svg.appendChild(rc.line(50, 14, 50, 96, { stroke, strokeWidth: 2.5, roughness: 1 }));
  },
  hearts(svg, rc, [fill, stroke]) {
    svg.appendChild(rc.path(
      "M50 88 C14 62 8 36 28 24 C40 17 50 26 50 34 C50 26 60 17 72 24 C92 36 86 62 50 88 Z",
      { fill, stroke, fillStyle: "solid", strokeWidth: 2.5, roughness: 1.3 }
    ));
  },
  rain(svg, rc, [, stroke]) {
    svg.appendChild(rc.line(58, 0, 42, 100, { stroke, strokeWidth: 5, roughness: 0.6 }));
  },
};
