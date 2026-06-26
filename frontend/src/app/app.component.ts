import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { PoToolbarModule } from '@po-ui/ng-components';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet, PoToolbarModule],
  templateUrl: './app.component.html'
})
export class AppComponent {
  title = 'Gerenciador de Tarefas';
}
