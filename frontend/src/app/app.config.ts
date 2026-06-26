import { ApplicationConfig } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient } from '@angular/common/http';
import { provideAnimationsAsync } from '@angular/platform-browser/animations/async';
import { routes } from './app.routes';

/**
 * Configuracao principal da aplicacao standalone (Angular 17).
 *
 * provideAnimationsAsync: necessario para os componentes do PO-UI
 * provideHttpClient: necessario para o TarefaService
 * provideRouter: rotas da aplicacao
 */
export const appConfig: ApplicationConfig = {
  providers: [
    provideRouter(routes),
    provideHttpClient(),
    provideAnimationsAsync()
  ]
};
